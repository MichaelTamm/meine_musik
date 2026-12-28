package de.michaeltamm.meine_musik_native;

import static org.junit.Assert.assertEquals;
import static org.junit.Assert.assertNull;

import org.junit.Test;

public class MeineMusikNativeMethodsImplTest {

  @Test
  public void handlesNullAndEmptyAndAsciiStrings() {
    assertNull(MeineMusikNativeMethodsImpl._fixEncodingProblems(null));
    assertEquals("", MeineMusikNativeMethodsImpl._fixEncodingProblems(""));
    assertEquals("Hello World", MeineMusikNativeMethodsImpl._fixEncodingProblems("Hello World"));
  }

  @Test
  public void fixesUtf8MisreadAsWindows1252OrLatin1() {
    assertEquals("Ein Wort hätte gereicht", MeineMusikNativeMethodsImpl._fixEncodingProblems("Ein Wort hÃ¤tte gereicht"));
    assertEquals("Mädchen", MeineMusikNativeMethodsImpl._fixEncodingProblems("MÃ¤dchen"));
    assertEquals("Schön", MeineMusikNativeMethodsImpl._fixEncodingProblems("SchÃ¶n"));
    assertEquals("für", MeineMusikNativeMethodsImpl._fixEncodingProblems("fÃ¼r"));
    assertEquals("Ärger", MeineMusikNativeMethodsImpl._fixEncodingProblems("Ã„rger"));
    assertEquals("Ärger", MeineMusikNativeMethodsImpl._fixEncodingProblems("Ã\u0084rger"));
    assertEquals("Öffnung", MeineMusikNativeMethodsImpl._fixEncodingProblems("Ã–ffnung"));
    assertEquals("Übung", MeineMusikNativeMethodsImpl._fixEncodingProblems("Ãœbung"));
    assertEquals("Straße", MeineMusikNativeMethodsImpl._fixEncodingProblems("StraÃŸe"));
    assertEquals("It’s", MeineMusikNativeMethodsImpl._fixEncodingProblems("Itâ€™s"));
    assertEquals("„Hallo“ – Welt… 10 €", MeineMusikNativeMethodsImpl._fixEncodingProblems("â€žHalloâ€œ â€“ Weltâ€¦ 10 â‚¬"));
    assertEquals("🎵", MeineMusikNativeMethodsImpl._fixEncodingProblems("ðŸŽµ"));
  }

  @Test
  public void fixesDoubleEncodedUtf8() {
    assertEquals("Ein Wort hätte gereicht", MeineMusikNativeMethodsImpl._fixEncodingProblems("Ein Wort hÃƒÂ¤tte gereicht"));
  }

  @Test
  public void fixesMixedValidAndMojibakeText() {
    assertEquals("Don’t – hätte", MeineMusikNativeMethodsImpl._fixEncodingProblems("Don’t – hÃ¤tte"));
  }

  @Test
  public void fixesStrayC1ControlCharsFromWin1252ReadAsLatin1() {
    assertEquals("It’s – „test“", MeineMusikNativeMethodsImpl._fixEncodingProblems("It\u0092s \u0096 \u0084test\u0093"));
  }

  @Test
  public void preservesValidUtf8Strings() {
    assertEquals("Träume in stiller Nacht", MeineMusikNativeMethodsImpl._fixEncodingProblems("Träume in stiller Nacht"));
    assertEquals("Schön, dass du wieder da bist", MeineMusikNativeMethodsImpl._fixEncodingProblems("Schön, dass du wieder da bist"));
    assertEquals("ÄÖÜäöüß", MeineMusikNativeMethodsImpl._fixEncodingProblems("ÄÖÜäöüß"));
    assertEquals("Café, Señor, São Paulo", MeineMusikNativeMethodsImpl._fixEncodingProblems("Café, Señor, São Paulo"));
    assertEquals("CAFÉ’S & BÖ’S", MeineMusikNativeMethodsImpl._fixEncodingProblems("CAFÉ’S & BÖ’S"));
    assertEquals("Don’t stop – music 🎵", MeineMusikNativeMethodsImpl._fixEncodingProblems("Don’t stop – music 🎵"));
  }

  @Test
  public void trimsMetadataWhitespace() {
    assertNull(MeineMusikNativeMethodsImpl._fixMetadata(null));
    assertEquals("", MeineMusikNativeMethodsImpl._fixMetadata("   "));
    assertEquals("Phil Collins", MeineMusikNativeMethodsImpl._fixMetadata("Phil Collins                  "));
    assertEquals("Sussudio", MeineMusikNativeMethodsImpl._fixMetadata("  Sussudio                      "));
    assertEquals("Schön", MeineMusikNativeMethodsImpl._fixMetadata(" SchÃ¶n   "));
  }
}
