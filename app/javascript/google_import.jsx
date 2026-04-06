import React from "react";
import { createRoot } from "react-dom/client";
import { GoogleImportPage } from "./pages/google_import_page";

const mountNode = document.getElementById("google-import-app");
if (mountNode) {
  createRoot(mountNode).render(<GoogleImportPage />);
}
