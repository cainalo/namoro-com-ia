import { useEffect, useState } from "react";
import { Capacitor } from "@capacitor/core";
import { ArrowDownToLine, Download, X } from "lucide-react";
import { NativeUpdate } from "@/lib/native-update";
import { findLatestMoradosUpdate, readInstalledMoradosBuild, type MoradosAvailableUpdate, type MoradosRelease } from "@/lib/morados-updates";
import "./morados-update.css";

export function MoradosUpdateNotice() {
  const [available, setAvailable] = useState<MoradosAvailableUpdate | null>(null);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState("");
  const [dismissed, setDismissed] = useState(false);

  useEffect(() => {
    if (!Capacitor.isNativePlatform()) return;
    let active = true;

    async function checkForUpdate() {
      try {
        const currentBuild = await readInstalledMoradosBuild();
        const response = await fetch(
          "https://api.github.com/repos/cainalo/namoro-com-ia/releases?per_page=100",
          { cache: "no-store", headers: { Accept: "application/vnd.github+json" } },
        );
        if (!response.ok) throw new Error("A consulta de atualizações não respondeu.");
        const releases = await response.json() as MoradosRelease[];
        const update = findLatestMoradosUpdate(releases, currentBuild);
        if (!active || !update) return;

        if (window.localStorage.getItem("morados:update:dismissed") === String(update.build)) {
          setDismissed(true);
          return;
        }
        setAvailable(update);
      } catch (error) {
        console.info("O Morados verificará atualizações novamente quando houver conexão.", error);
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
      const result = await NativeUpdate.downloadAndInstall({
        url: available.url,
        sha256: available.sha256,
      });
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

  if (!available || dismissed || !Capacitor.isNativePlatform()) return null;

  return (
    <aside className="morados-update-notice" aria-label="Atualização do aplicativo disponível">
      <span className="morados-update-icon" aria-hidden="true"><ArrowDownToLine size={19} /></span>
      <div className="morados-update-copy">
        <span className="morados-update-eyebrow">ATUALIZAÇÃO DISPONÍVEL</span>
        <strong>{available.label}</strong>
        <p>Uma nova versão do Morados está pronta para instalar.</p>
        {message && <small role="status">{message}</small>}
        <button type="button" onClick={() => void installUpdate()} disabled={busy}>
          {busy ? "Baixando e conferindo…" : "Baixar e instalar"} <Download size={15} />
        </button>
      </div>
      <button
        className="morados-update-dismiss"
        type="button"
        aria-label="Dispensar aviso desta versão"
        onClick={() => {
          window.localStorage.setItem("morados:update:dismissed", String(available.build));
          setDismissed(true);
        }}
      ><X size={17} /></button>
    </aside>
  );
}