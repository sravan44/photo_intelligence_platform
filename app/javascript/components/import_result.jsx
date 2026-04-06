import React from "react";

export function ImportResult({ result }) {
  if (!result) return null;

  return (
    <div style={{ marginTop: "1rem" }}>
      <p className={result.ok ? "ok" : "err"}>{result.message}</p>
      {result.status && <p>Status: {result.status}</p>}
      {result.bodyText && <pre>{result.bodyText}</pre>}
    </div>
  );
}
