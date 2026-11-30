import { useEffect, useState } from "react";
import { Capacitor } from "@capacitor/core";
import { ArrowDownToLine, Download, X } from "lucide-react";
import { NativeUpdate } from "@/lib/native-update";

type ReleaseAsset = { name: string; browser_download_url: string; digest?: string | null };
type GitHubRelease = { tag_name?: string; name?: string; assets?: ReleaseAsset[] };
type AvailableUpdate = { build: number; label: string; url: string; sha256: string };

export function FidesUpdateNotice() {
  const [available, setAvailable] = useState<AvailableUpdate | null>(null);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState("");
  const [dismissed, setDismissed] = useState(false);

  useEffect(() => {
    if (!Capacitor.isNativePlatform()) return;
    let active = true;
    async function checkForUpdate() {
      try {
        let currentBuild = 387;
        try {
          const buildResponse = await fetch("/app-build.json", { cache: "no-store" });
          if (buildResponse.ok) {
            const info = await buildResponse.json() as { build?: number };
            if (typeof info.build === "number") currentBuild = info.build;
          }
        } catch {
          // Instalações anteriores ao build 388 usam o último número conhecido.
        }

        const response = await fetch("https://api.github.com/repos/cainalo/namoro-com-ia/releases/latest", {
          cache: "no-store",
          headers: { Accept: "application/vnd.github+json" }
        });
        if (!response.ok) throw new Error("A consulta de atualizações não respondeu.");
        const release = await response.json() as GitHubRelease;
        const match = /^fides-et-oratio-capacitor-(\d+)$/.exec(release.tag_name ?? "");
        const build = match ? Number(match[1]) : 0;
        const asset = release.assets?.find((item) => item.name === "Fides-et-Oratio-Android.apk");
        const digest = asset?.digest?.replace(/^sha256:/, "") ?? "";
        if (!active || !asset || build <= currentBuild || !/^[a-f0-9]{64}$/i.test(digest)) return;

        if (window.localStorage.getItem("fides:update:dismissed") === String(build)) {
          setDismissed(true);
          return;
        }
        setAvailable({
          build,
          label: release.name ?? ("Atualização " + build),
          url: asset.browser_download_url,
          sha256: digest
        });
      } catch (error) {
        console.info("O Fides et Oratio verificará atualizações na próxima abertura com internet.", error);
      }
    }
    void checkForUpdate();
    return () => { active = false; };
  }, []);

  async function installUpdate() {
    if (!available || busy) return;
    setBusy(true);
    setMessage("");
    try {
      const result = await NativeUpdate.downloadAndInstall({ url: available.url, sha256: available.sha256 });
      if (result.permissionRequired) {
        setMessage("O Android abriu as configurações. Permita a instalação de apps desta origem e toque novamente no botão.");
      } else {
        setMessage("Arquivo verificado. Confirme a instalação na tela do Android.");
      }
    } catch (error) {
      setMessage(error instanceof Error ? error.message : "Não foi possível baixar a atualização.");
    } finally {
      setBusy(false);
    }
  }

  if (!available || dismissed) return null;
  return (
    <aside className="fides-update-notice">
      <span className="fides-update-mark"><ArrowDownToLine size={20} /></span>
      <div className="fides-update-copy">
        <span className="fides-overline">ATUALIZAÇÃO DISPONÍVEL</span>
        <strong>{available.label}</strong>
        <p>Uma nova versão do Fides et Oratio está pronta para baixar.</p>
        {message && <small role="status">{message}</small>}
        <button type="button" onClick={() => void installUpdate()} disabled={busy}>
          {busy ? "Baixando e conferindo…" : "Baixar e instalar"} <Download size={15} />
        </button>
      </div>
      <button className="fides-update-dismiss" type="button" aria-label="Dispensar aviso desta versão" onClick={() => {
        window.localStorage.setItem("fides:update:dismissed", String(available.build));
        setDismissed(true);
      }}><X size={17} /></button>
    </aside>
  );
}
