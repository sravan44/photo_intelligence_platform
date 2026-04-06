import React from "react";

export function PhotosTable({ photos }) {
  if (!photos || photos.length === 0) {
    return <p>No photos found for the current page.</p>;
  }

  return (
    <table>
      <thead>
        <tr>
          <th>ID</th>
          <th>SHA256</th>
          <th>Taken At</th>
          <th>Created At</th>
        </tr>
      </thead>
      <tbody>
        {photos.map((photo) => (
          <tr key={photo.id}>
            <td>{photo.id}</td>
            <td><code>{photo.sha256 || "-"}</code></td>
            <td>{photo.taken_at || "-"}</td>
            <td>{photo.created_at || "-"}</td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}
