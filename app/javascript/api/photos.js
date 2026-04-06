export async function listPhotos({ token, page = 0, per = 25 }) {
  const params = new URLSearchParams({
    page: String(page),
    per: String(per)
  });

  const response = await fetch(`/photos?${params.toString()}`, {
    headers: {
      Authorization: `Bearer ${token}`
    }
  });

  if (!response.ok) {
    return {
      ok: false,
      status: response.status,
      bodyText: await response.text()
    };
  }

  return {
    ok: true,
    status: response.status,
    photos: await response.json()
  };
}
