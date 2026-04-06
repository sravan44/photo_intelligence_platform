import React, { useState } from "react";
import { listPhotos } from "../api/photos";
import { PhotosTable } from "../components/photos_table";

export function PhotosIndexPage() {
  const [token, setToken] = useState("development-token");
  const [page, setPage] = useState(0);
  const [per, setPer] = useState(25);
  const [loading, setLoading] = useState(false);
  const [result, setResult] = useState(null);

  async function loadPhotos(nextPage = page) {
    setLoading(true);
    setResult(null);
    try {
      const response = await listPhotos({ token, page: nextPage, per });
      if (response.ok) {
        setPage(nextPage);
        setResult({
          ok: true,
          status: response.status,
          photos: response.photos
        });
      } else {
        setResult({
          ok: false,
          status: response.status,
          bodyText: response.bodyText
        });
      }
    } catch (error) {
      setResult({
        ok: false,
        bodyText: String(error)
      });
    } finally {
      setLoading(false);
    }
  }

  return (
    <div>
      <div className="card">
        <div className="row">
          <label htmlFor="photosToken">API Bearer Token</label>
          <input
            id="photosToken"
            type="text"
            value={token}
            onChange={(e) => setToken(e.target.value)}
            placeholder="development-token"
          />
        </div>
        <div className="row">
          <label htmlFor="per">Per page</label>
          <input
            id="per"
            type="number"
            min="1"
            max="100"
            value={per}
            onChange={(e) => setPer(Number(e.target.value || 25))}
          />
        </div>
        <button type="button" onClick={() => loadPhotos(0)} disabled={loading}>
          {loading ? "Loading..." : "Load Photos"}
        </button>
        <button
          type="button"
          className="secondary"
          onClick={() => loadPhotos(Math.max(page - 1, 0))}
          disabled={loading || page <= 0}
        >
          Prev
        </button>
        <button
          type="button"
          className="secondary"
          onClick={() => loadPhotos(page + 1)}
          disabled={loading}
        >
          Next
        </button>
      </div>

      {result && !result.ok && (
        <div className="card">
          <p className="err">Failed to load photos{result.status ? ` (${result.status})` : ""}.</p>
          {result.bodyText && <pre>{result.bodyText}</pre>}
        </div>
      )}

      {result && result.ok && (
        <div className="card">
          <p>Showing page <strong>{page}</strong> with up to <strong>{per}</strong> items.</p>
          <PhotosTable photos={result.photos} />
        </div>
      )}
    </div>
  );
}
