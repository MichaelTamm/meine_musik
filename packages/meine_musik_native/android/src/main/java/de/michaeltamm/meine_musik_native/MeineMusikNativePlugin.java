package de.michaeltamm.meine_musik_native;

import android.content.Context;

import androidx.annotation.NonNull;

import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.BinaryMessenger;

public class MeineMusikNativePlugin implements FlutterPlugin {
  private BinaryMessenger binaryMessenger;

  @Override
  public void onAttachedToEngine(@NonNull FlutterPluginBinding binding) {
    final Context applicationContext = binding.getApplicationContext();
    binaryMessenger = binding.getBinaryMessenger();
    MeineMusikPigeonApi.MeineMusikNativeMethods.setUp(
      binaryMessenger,
      new MeineMusikNativeMethodsImpl(applicationContext)
    );
  }

  @Override
  public void onDetachedFromEngine(@NonNull FlutterPluginBinding binding) {
    if (binaryMessenger != null) {
      MeineMusikPigeonApi.MeineMusikNativeMethods.setUp(binaryMessenger, null);
      binaryMessenger = null;
    }
  }
}
