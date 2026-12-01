import { api } from './api.js';
import { element, emptyState, refreshWishCount, toast } from './app.js';
import { productCard } from './catalog.js';

const grid = document.querySelector('#product-grid');
const search = document.querySelector('#search');
const category = document.querySelector('#category');
const resultCount = document.querySelector('#result-count');
let liked = new Set();
let requestNumber = 0;
let timer;

// Ask MySQL to filter products rather than keeping a hardcoded JS catalogue.
async function showProducts() {
  const thisRequest = ++requestNumber;
  const params = new URLSearchParams({ search: search.value, category: category.value });
  try {
    const products = await api(`/products?${params}`);
    if (thisRequest !== requestNumber) return;
    grid.replaceChildren();
    resultCount.textContent = `${products.length} products`;
    if (!products.length) {
      grid.append(emptyState('No matches found', 'Try a different keyword or category.', '/products', 'Show all products'));
      return;
    }
    products.forEach(product => grid.append(productCard(product, liked)));
  } catch (error) {
    if (thisRequest !== requestNumber) return;
    grid.replaceChildren(emptyState('Cannot load products', error.message));
    toast(error.message, true);
  }
}

// Populate the category filter using database records.
async function initialize() {
  try {
    liked = new Set(await refreshWishCount());
    const categories = await api('/categories');
    for (const name of categories) {
      const option = element('option', '', name);
      option.value = name;
      category.append(option);
    }
    await showProducts();
  } catch (error) { grid.replaceChildren(emptyState('Unable to load catalogue', error.message)); }
}
search.addEventListener('input', () => { clearTimeout(timer); timer = setTimeout(showProducts, 220); });
category.addEventListener('change', showProducts);
initialize();
