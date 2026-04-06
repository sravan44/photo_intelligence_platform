import React from "react";

export function GoogleImportForm({
  token,
  userId,
  externalIdsRaw,
  submitting,
  onTokenChange,
  onUserIdChange,
  onExternalIdsChange,
  onSubmit
}) {
  return (
    <form onSubmit={onSubmit}>
      <div className="row">
        <label htmlFor="token">API Bearer Token</label>
        <input
          id="token"
          type="text"
          value={token}
          onChange={(e) => onTokenChange(e.target.value)}
          placeholder="development-token"
        />
      </div>

      <div className="row">
        <label htmlFor="userId">User ID</label>
        <input
          id="userId"
          type="number"
          value={userId}
          onChange={(e) => onUserIdChange(e.target.value)}
          placeholder="1"
        />
      </div>

      <div className="row">
        <label htmlFor="externalIds">Google Drive File IDs (comma or newline separated)</label>
        <textarea
          id="externalIds"
          value={externalIdsRaw}
          onChange={(e) => onExternalIdsChange(e.target.value)}
          placeholder={"1A2B3C...\n4D5E6F..."}
        />
      </div>

      <button type="submit" disabled={submitting}>
        {submitting ? "Submitting..." : "Start Import"}
      </button>
    </form>
  );
}
