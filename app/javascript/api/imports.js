export async function enqueueGoogleImport({ token, userId, externalIds }) {
  const response = await fetch("/imports/google", {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${token}`
    },
    body: JSON.stringify({
      user_id: Number(userId),
      external_ids: externalIds
    })
  });

  if (response.ok) {
    return {
      ok: true,
      status: response.status
    };
  }

  return {
    ok: false,
    status: response.status,
    bodyText: await response.text()
  };
}
