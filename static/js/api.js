// Send API requests to Flask and display meaningful messages for MySQL failures.
export async function api(path, options = {}) {
  const settings = { ...options, headers: { ...(options.headers || {}) } };
  if (options.body && !(options.body instanceof FormData)) {
    settings.headers['Content-Type'] = 'application/json';
  }
  const response = await fetch(`/api${path}`, settings);
  if (!response.ok) {
    const detail = await response.json().catch(() => ({}));
    throw new Error(detail.error || `Request failed (${response.status}).`);
  }
  return response.status === 204 ? null : response.json();
}

// Keep write operations consistent and avoid duplicating fetch boilerplate.
export function sendJson(path, method, value) {
  return api(path, { method, body: JSON.stringify(value) });
}
