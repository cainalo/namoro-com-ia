package br.com.fidesetoratio.app;

import android.content.Intent;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;

import androidx.core.content.FileProvider;

import com.getcapacitor.JSObject;
import com.getcapacitor.Plugin;
import com.getcapacitor.PluginCall;
import com.getcapacitor.PluginMethod;
import com.getcapacitor.annotation.CapacitorPlugin;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.security.MessageDigest;
import java.util.Locale;

@CapacitorPlugin(name = "NativeUpdate")
public class NativeUpdatePlugin extends Plugin {
    private static final String RELEASE_PREFIX =
        "https://github.com/cainalo/namoro-com-ia/releases/download/";
    private static final long MAX_APK_BYTES = 80L * 1024L * 1024L;

    @PluginMethod
    public void openExternalUrl(PluginCall call) {
        String rawUrl = call.getString("url", "");
        Uri uri = Uri.parse(rawUrl);
        if (!"https".equalsIgnoreCase(uri.getScheme()) || uri.getHost() == null) {
            call.reject("Somente endereços HTTPS podem ser abertos.");
            return;
        }
        try {
            Intent intent = new Intent(Intent.ACTION_VIEW, uri);
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            getActivity().startActivity(intent);
            call.resolve();
        } catch (Exception error) {
            call.reject("Não foi possível abrir o endereço externo.", error);
        }
    }

    @PluginMethod
    public void downloadAndInstall(PluginCall call) {
        String rawUrl = call.getString("url", "");
        String expectedSha = call.getString("sha256", "").toLowerCase(Locale.ROOT);
        if (!rawUrl.startsWith(RELEASE_PREFIX)) {
            call.reject("A atualização não veio da página oficial de releases do Fides et Oratio.");
            return;
        }
        if (!expectedSha.matches("[a-f0-9]{64}")) {
            call.reject("O código SHA-256 da atualização é inválido.");
            return;
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O
            && !getContext().getPackageManager().canRequestPackageInstalls()) {
            try {
                Intent settings = new Intent(
                    Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                    Uri.parse("package:" + getContext().getPackageName())
                );
                settings.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
                getActivity().startActivity(settings);
                JSObject result = new JSObject();
                result.put("permissionRequired", true);
                call.resolve(result);
            } catch (Exception error) {
                call.reject("Não foi possível abrir as configurações de instalação do Android.", error);
            }
            return;
        }

        call.setKeepAlive(true);
        new Thread(() -> downloadVerifyAndInstall(call, rawUrl, expectedSha), "FidesUpdateDownload").start();
    }

    private void downloadVerifyAndInstall(PluginCall call, String rawUrl, String expectedSha) {
        File output = null;
        try {
            File directory = new File(getContext().getCacheDir(), "updates");
            if (!directory.exists() && !directory.mkdirs()) {
                throw new IllegalStateException("Não foi possível preparar o espaço temporário da atualização.");
            }
            output = new File(directory, "fides-et-oratio-update.apk");
            if (output.exists() && !output.delete()) {
                throw new IllegalStateException("Não foi possível substituir o arquivo temporário anterior.");
            }

            HttpURLConnection connection = (HttpURLConnection) new URL(rawUrl).openConnection();
            connection.setConnectTimeout(20000);
            connection.setReadTimeout(30000);
            connection.setInstanceFollowRedirects(true);
            connection.setRequestProperty("User-Agent", "Fides-et-Oratio-Android");
            int status = connection.getResponseCode();
            if (status != HttpURLConnection.HTTP_OK) {
                connection.disconnect();
                throw new IllegalStateException("O servidor de atualização respondeu com HTTP " + status + ".");
            }
            long announcedLength = connection.getContentLengthLong();
            if (announcedLength > MAX_APK_BYTES) {
                connection.disconnect();
                throw new IllegalStateException("O arquivo de atualização excede o tamanho permitido.");
            }

            MessageDigest digest = MessageDigest.getInstance("SHA-256");
            long written = 0L;
            try (InputStream input = connection.getInputStream();
                 FileOutputStream stream = new FileOutputStream(output)) {
                byte[] buffer = new byte[16384];
                int count;
                while ((count = input.read(buffer)) != -1) {
                    written += count;
                    if (written > MAX_APK_BYTES) {
                        throw new IllegalStateException("O arquivo de atualização excede o tamanho permitido.");
                    }
                    digest.update(buffer, 0, count);
                    stream.write(buffer, 0, count);
                }
                stream.getFD().sync();
            } finally {
                connection.disconnect();
            }
            if (written == 0L || (announcedLength > 0 && written != announcedLength)) {
                throw new IllegalStateException("O download da atualização ficou incompleto.");
            }

            String actualSha = toHex(digest.digest());
            if (!expectedSha.equals(actualSha)) {
                output.delete();
                throw new SecurityException("A verificação SHA-256 falhou. O arquivo não será instalado.");
            }

            Uri apkUri = FileProvider.getUriForFile(
                getContext(),
                getContext().getPackageName() + ".fileprovider",
                output
            );
            Intent install = new Intent(Intent.ACTION_VIEW);
            install.setDataAndType(apkUri, "application/vnd.android.package-archive");
            install.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_GRANT_READ_URI_PERMISSION);

            getActivity().runOnUiThread(() -> {
                try {
                    getActivity().startActivity(install);
                    call.setKeepAlive(false);
                    JSObject result = new JSObject();
                    result.put("launched", true);
                    call.resolve(result);
                } catch (Exception error) {
                    call.setKeepAlive(false);
                    call.reject("O Android não conseguiu abrir o instalador.", error);
                }
            });
        } catch (Exception error) {
            if (output != null && output.exists()) output.delete();
            call.setKeepAlive(false);
            call.reject(error.getMessage() == null ? "Falha ao baixar a atualização." : error.getMessage(), error);
        }
    }

    private String toHex(byte[] bytes) {
        StringBuilder result = new StringBuilder(bytes.length * 2);
        for (byte value : bytes) result.append(String.format(Locale.ROOT, "%02x", value));
        return result.toString();
    }
}
