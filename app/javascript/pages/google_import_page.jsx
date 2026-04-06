import React, { useMemo, useState } from "react";
import { enqueueGoogleImport } from "../api/imports";
import { GoogleImportForm } from "../components/google_import_form";
import { ImportResult } from "../components/import_result";

export function GoogleImportPage() {
  const [token, setToken] = useState("development-token");
  const [userId, setUserId] = useState("");
  const [externalIdsRaw, setExternalIdsRaw] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const [result, setResult] = useState(null);

  const externalIds = useMemo(() => {
    return externalIdsRaw
      .split(/[\n,]/g)
      .map((id) => id.trim())
      .filter(Boolean);
  }, [externalIdsRaw]);

  async function submitImport(event) {
    event.preventDefault();
    setResult(null);

    if (!userId.trim()) {
      setResult({ ok: false, message: "User ID is required." });
      return;
    }
    if (externalIds.length === 0) {
      setResult({ ok: false, message: "Add at least one Google Drive file ID." });
      return;
    }

    setSubmitting(true);
    try {
      const response = await enqueueGoogleImport({
        token,
        userId,
        externalIds
      });

      if (response.ok) {
        setResult({
          ok: true,
          message: `Queued ${externalIds.length} import job(s).`,
          status: response.status
        });
      } else {
        setResult({
          ok: false,
          message: `Import failed (${response.status}).`,
          status: response.status,
          bodyText: response.bodyText
        });
      }
    } catch (error) {
      setResult({
        ok: false,
        message: "Request failed. Check server logs and network.",
        bodyText: String(error)
      });
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <div className="card">
      <GoogleImportForm
        token={token}
        userId={userId}
        externalIdsRaw={externalIdsRaw}
        submitting={submitting}
        onTokenChange={setToken}
        onUserIdChange={setUserId}
        onExternalIdsChange={setExternalIdsRaw}
        onSubmit={submitImport}
      />
      <ImportResult result={result} />
    </div>
  );
}
