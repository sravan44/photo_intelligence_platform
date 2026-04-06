import React from "react";
import { createRoot } from "react-dom/client";
import { PhotosIndexPage } from "./pages/photos_index_page";

const mountNode = document.getElementById("photos-index-app");
if (mountNode) {
  createRoot(mountNode).render(<PhotosIndexPage />);
}
