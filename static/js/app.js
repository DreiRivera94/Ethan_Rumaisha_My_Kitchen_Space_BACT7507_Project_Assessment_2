import { api } from './api.js';

// Make safe text nodes; never inject database strings into HTML snippets.
export function element(tag, className = '', text = '') {
  const node = document.createElement(tag);
  if (className) node.className = className;
  node.textContent = text;
  return node;
}

// Use the same New Zealand dollar display throughout the five pages.
export const money = amount => new Intl.NumberFormat('en-NZ', {
  style: 'currency', currency: 'NZD', maximumFractionDigits: 2,
}).format(Number(amount));

// Show accessible success/error alerts without blocking interactions.
let toastTimer;
export function toast(message, error = false) {
  const box = document.querySelector('#toast');
  if (!box) return;
  clearTimeout(toastTimer);
  box.textContent = message;
  box.classList.toggle('error', error);
  box.hidden = false;
  toastTimer = setTimeout(() => { box.hidden = true; }, 3800);
}

// Render the same friendly empty state on catalogue, wishlist and gallery.
export function emptyState(heading, message, url, label) {
  const panel = element('div', 'empty');
  panel.append(element('h3', '', heading), element('p', '', message));
  if (url) {
    const button = element('a', 'button', label);
    button.href = url;
    panel.append(button);
  }
  return panel;
}

// Fetch the wishlist total from MySQL for the navigation count badge.
export async function refreshWishCount() {
  try {
    const selected = await api('/wishlist');
    const count = document.querySelector('#wish-count');
    if (count) count.textContent = selected.length;
    return selected;
  } catch { return []; }
}
refreshWishCount();
