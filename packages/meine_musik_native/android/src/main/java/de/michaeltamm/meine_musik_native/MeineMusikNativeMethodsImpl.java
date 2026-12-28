package de.michaeltamm.meine_musik_native;

import android.content.ContentResolver;
import android.content.Context;
import android.content.pm.PackageInfo;
import android.content.pm.PackageManager;
import android.database.Cursor;
import android.media.MediaMetadataRetriever;
import android.net.Uri;
import android.os.Build;
import android.provider.MediaStore;

import androidx.annotation.NonNull;

import java.util.ArrayList;
import java.util.List;

public class MeineMusikNativeMethodsImpl implements MeineMusikPigeonApi.MeineMusikNativeMethods {

  private final Context applicationContext;
  private final ContentResolver contentResolver;

  public MeineMusikNativeMethodsImpl(Context applicationContext) {
    this.applicationContext = applicationContext;
    this.contentResolver = applicationContext.getContentResolver();
  }

  @Override
  public void getAppVersion(@NonNull MeineMusikPigeonApi.Result<String> result) {
    try {
      final PackageInfo packageInfo = applicationContext.getPackageManager().getPackageInfo(applicationContext.getPackageName(), 0);
      result.success(packageInfo.versionName != null ? packageInfo.versionName : "");
    } catch (PackageManager.NameNotFoundException e) {
      result.error(e);
    }
  }

  @Override
  @SuppressWarnings("deprecation")
  public void getBuildNumber(@NonNull MeineMusikPigeonApi.Result<Long> result) {
    try {
      final PackageInfo packageInfo = applicationContext.getPackageManager().getPackageInfo(applicationContext.getPackageName(), 0);
      final long buildNumber = Build.VERSION.SDK_INT >= Build.VERSION_CODES.P
        ? packageInfo.getLongVersionCode()
        : packageInfo.versionCode;
      result.success(buildNumber);
    } catch (PackageManager.NameNotFoundException e) {
      result.error(e);
    }
  }

  @Override
  public void getApiLevel(@NonNull MeineMusikPigeonApi.Result<Long> result) {
    result.success((long) Build.VERSION.SDK_INT);
  }

  private static final String[] _projectionWithoutCdTrackNumber = {
    MediaStore.Audio.Media._ID,
    MediaStore.Audio.Media.DATA,
    MediaStore.Audio.Media.SIZE,
    MediaStore.Audio.Media.TITLE,
    MediaStore.Audio.Media.ARTIST,
    MediaStore.Audio.Media.ALBUM,
    MediaStore.Audio.Media.DURATION,
  };

  private static final String[] _projectionWithCdTrackNumber = {
    MediaStore.Audio.Media._ID,
    MediaStore.Audio.Media.DATA,
    MediaStore.Audio.Media.SIZE,
    MediaStore.Audio.Media.TITLE,
    MediaStore.Audio.Media.ARTIST,
    MediaStore.Audio.Media.ALBUM,
    MediaStore.Audio.Media.DURATION,
    MediaStore.Audio.Media.CD_TRACK_NUMBER,
  };

  @Override
  public void findAll(@NonNull MeineMusikPigeonApi.Result<List<MeineMusikPigeonApi.AudioFile>> result) {
    final List<MeineMusikPigeonApi.AudioFile> audioFiles = new ArrayList<>();
    try {
      final int apiLevel = Build.VERSION.SDK_INT;
      final String[] projection = apiLevel < 30 ? _projectionWithoutCdTrackNumber : _projectionWithCdTrackNumber;
      for (final Uri uri : new Uri[]{MediaStore.Audio.Media.INTERNAL_CONTENT_URI, MediaStore.Audio.Media.EXTERNAL_CONTENT_URI}) {
        try (final Cursor cursor = contentResolver.query(
          uri,
          projection,
          MediaStore.Audio.Media.DATA + " NOT LIKE '/system/media/%'",
          null,
          null
        )) {
          if (cursor == null) {
            throw new RuntimeException("cursor == null");
          }
          try {
            while (cursor.moveToNext()) {
              final MeineMusikPigeonApi.AudioFile audioFile = new MeineMusikPigeonApi.AudioFile();
              audioFile.setId(cursor.getLong(0));
              audioFile.setPath(cursor.getString(1));
              audioFile.setSizeInBytes(cursor.getLong(2));
              audioFile.setTitle(_fixMetadata(cursor.getString(3)));
              audioFile.setArtist(_fixMetadata(cursor.getString(4)));
              audioFile.setAlbum(_fixMetadata(cursor.getString(5)));
              audioFile.setDurationInMilliseconds(cursor.getLong(6));
              audioFile.setTrackNumber(apiLevel < 30 ? 0 : _parseTrackNumber(cursor.getString(7)));
              audioFiles.add(audioFile);
            }
          } finally {
            cursor.close();
          }
        }
      }
    } catch (RuntimeException e) {
      result.error(e);
      return;
    }
    result.success(audioFiles);
  }

  @Override
  public void getAlbumCover(@NonNull String path, @NonNull MeineMusikPigeonApi.NullableResult<byte[]> result) {
    final MediaMetadataRetriever mmr = new MediaMetadataRetriever();
    try {
      mmr.setDataSource(path);
      byte[] albumCover = mmr.getEmbeddedPicture();
      result.success(albumCover);
    } catch (Exception e) {
      result.error(e);
    } finally {
      try {
        mmr.release();
      } catch (Exception ignored) {}
    }
  }

  static Long _parseTrackNumber(String s) {
    try {
      return Long.parseLong(s, 10);
    } catch (NumberFormatException ignored) {
      return 0L;
    }
  }

  static String _fixMetadata(String s) {
    final String fixed = _fixEncodingProblems(s);
    return fixed == null ? null : fixed.trim();
  }

  static String _fixEncodingProblems(String s) {
    if (s == null || s.isEmpty()) {
      return s;
    }
    String current = s;
    for (int pass = 0; pass < 3; pass++) {
      final String decoded = _decodeUtf8FromWin1252OrLatin1(current);
      if (decoded.equals(current)) {
        break;
      }
      current = decoded;
    }
    return _fixStrayC1ControlCharsAsWin1252(current);
  }

  private static String _decodeUtf8FromWin1252OrLatin1(String s) {
    boolean hasNonAscii = false;
    for (int i = 0; i < s.length(); i++) {
      if (s.charAt(i) >= 0x80) {
        hasNonAscii = true;
        break;
      }
    }
    if (!hasNonAscii) {
      return s;
    }

    final StringBuilder sb = new StringBuilder(s.length());
    final int len = s.length();
    int i = 0;
    while (i < len) {
      final char c0 = s.charAt(i);
      final int b0 = _toWin1252OrLatin1Byte(c0);
      if (b0 >= 0xC2 && b0 <= 0xDF && i + 1 < len) {
        final char c1 = s.charAt(i + 1);
        final int b1 = _toWin1252OrLatin1Byte(c1);
        if (b1 >= 0x80 && b1 <= 0xBF) {
          final int cp = ((b0 & 0x1F) << 6) | (b1 & 0x3F);
          if (cp >= 0xA0 && !_isLikelyFalsePositive2Byte(b0, c1, cp)) {
            sb.appendCodePoint(cp);
            i += 2;
            continue;
          }
        }
      } else if (b0 >= 0xE0 && b0 <= 0xEF && i + 2 < len) {
        final int b1 = _toWin1252OrLatin1Byte(s.charAt(i + 1));
        final int b2 = _toWin1252OrLatin1Byte(s.charAt(i + 2));
        if (b1 >= 0x80 && b1 <= 0xBF && b2 >= 0x80 && b2 <= 0xBF) {
          final int cp = ((b0 & 0x0F) << 12) | ((b1 & 0x3F) << 6) | (b2 & 0x3F);
          if (cp >= 0x0800 && !(cp >= 0xD800 && cp <= 0xDFFF) && !_isNonCharacter(cp)) {
            sb.appendCodePoint(cp);
            i += 3;
            continue;
          }
        }
      } else if (b0 >= 0xF0 && b0 <= 0xF4 && i + 3 < len) {
        final int b1 = _toWin1252OrLatin1Byte(s.charAt(i + 1));
        final int b2 = _toWin1252OrLatin1Byte(s.charAt(i + 2));
        final int b3 = _toWin1252OrLatin1Byte(s.charAt(i + 3));
        if (b1 >= 0x80 && b1 <= 0xBF && b2 >= 0x80 && b2 <= 0xBF && b3 >= 0x80 && b3 <= 0xBF) {
          final int cp = ((b0 & 0x07) << 18) | ((b1 & 0x3F) << 12) | ((b2 & 0x3F) << 6) | (b3 & 0x3F);
          if (cp >= 0x10000 && cp <= 0x10FFFF && !_isNonCharacter(cp)) {
            sb.appendCodePoint(cp);
            i += 4;
            continue;
          }
        }
      }
      sb.append(c0);
      i++;
    }
    return sb.toString();
  }

  private static boolean _isLikelyFalsePositive2Byte(int b0, char c1, int cp) {
    if (b0 < 0xC4 || !_isTypographicPunctuation(c1)) {
      return false;
    }
    return (cp >= 0x0250 && cp <= 0x036F) || (cp >= 0x0591 && cp <= 0x07FF);
  }

  private static boolean _isTypographicPunctuation(char c) {
    return switch (c) {
      case '\u2018', '\u2019', '\u201C', '\u201D', '\u2013', '\u2014' -> true;
      default -> false;
    };
  }

  private static boolean _isNonCharacter(int cp) {
    return (cp & 0xFFFF) == 0xFFFE || (cp & 0xFFFF) == 0xFFFF || (cp >= 0xFDD0 && cp <= 0xFDEF);
  }

  private static String _fixStrayC1ControlCharsAsWin1252(String s) {
    StringBuilder sb = null;
    for (int i = 0; i < s.length(); i++) {
      final char c = s.charAt(i);
      if (c >= 0x80 && c <= 0x9F) {
        final char win1252 = _win1252FromC1Byte(c);
        if (win1252 != c) {
          if (sb == null) {
            sb = new StringBuilder(s.length());
            sb.append(s, 0, i);
          }
          sb.append(win1252);
          continue;
        }
      }
      if (sb != null) {
        sb.append(c);
      }
    }
    return sb != null ? sb.toString() : s;
  }

  private static int _toWin1252OrLatin1Byte(char c) {
    if (c <= 0xFF) {
      return c;
    }
    return switch (c) {
      case '\u20AC' -> 0x80;
      case '\u201A' -> 0x82;
      case '\u0192' -> 0x83;
      case '\u201E' -> 0x84;
      case '\u2026' -> 0x85;
      case '\u2020' -> 0x86;
      case '\u2021' -> 0x87;
      case '\u02C6' -> 0x88;
      case '\u2030' -> 0x89;
      case '\u0160' -> 0x8A;
      case '\u2039' -> 0x8B;
      case '\u0152' -> 0x8C;
      case '\u017D' -> 0x8E;
      case '\u2018' -> 0x91;
      case '\u2019' -> 0x92;
      case '\u201C' -> 0x93;
      case '\u201D' -> 0x94;
      case '\u2022' -> 0x95;
      case '\u2013' -> 0x96;
      case '\u2014' -> 0x97;
      case '\u02DC' -> 0x98;
      case '\u2122' -> 0x99;
      case '\u0161' -> 0x9A;
      case '\u203A' -> 0x9B;
      case '\u0153' -> 0x9C;
      case '\u017E' -> 0x9E;
      case '\u0178' -> 0x9F;
      default -> -1;
    };
  }

  private static char _win1252FromC1Byte(char c) {
    return switch (c) {
      case 0x80 -> '\u20AC';
      case 0x82 -> '\u201A';
      case 0x83 -> '\u0192';
      case 0x84 -> '\u201E';
      case 0x85 -> '\u2026';
      case 0x86 -> '\u2020';
      case 0x87 -> '\u2021';
      case 0x88 -> '\u02C6';
      case 0x89 -> '\u2030';
      case 0x8A -> '\u0160';
      case 0x8B -> '\u2039';
      case 0x8C -> '\u0152';
      case 0x8E -> '\u017D';
      case 0x91 -> '\u2018';
      case 0x92 -> '\u2019';
      case 0x93 -> '\u201C';
      case 0x94 -> '\u201D';
      case 0x95 -> '\u2022';
      case 0x96 -> '\u2013';
      case 0x97 -> '\u2014';
      case 0x98 -> '\u02DC';
      case 0x99 -> '\u2122';
      case 0x9A -> '\u0161';
      case 0x9B -> '\u203A';
      case 0x9C -> '\u0153';
      case 0x9E -> '\u017E';
      case 0x9F -> '\u0178';
      default -> c;
    };
  }
}
