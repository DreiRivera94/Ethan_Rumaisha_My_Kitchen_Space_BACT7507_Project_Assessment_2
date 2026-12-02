import { api } from './api.js';
import { emptyState, refreshWishCount } from './app.js';
import { productCard } from './catalog.js';
const grid = document.querySelector('#featured-products');

// Select examples from separate categories in the live MySQL catalogue.
async function loadFeatured() {
  try {
    const [products, wished] = await Promise.all([api('/products'), refreshWishCount()]);
    const picks = ['Cabinets & Counters', 'Small Appliances', 'Dining Furniture']
      .map(category => products.find(product => product.category === category)).filter(Boolean);
    grid.replaceChildren();
    picks.forEach(product => grid.append(productCard(product, new Set(wished))));
    if (!picks.length) grid.append(emptyState('Catalogue is empty', 'Run database/seed.sql to import the products.'));
  } catch (error) { grid.replaceChildren(emptyState('Catalogue unavailable', error.message)); }
}
loadFeatured();
