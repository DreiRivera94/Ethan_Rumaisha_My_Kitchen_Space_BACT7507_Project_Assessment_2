import { api } from './api.js';
import { emptyState, refreshWishCount } from './app.js';
import { productCard } from './catalog.js';

const grid = document.querySelector('#wishlist-grid');

// Load wishlist IDs and their live MySQL product records for the selected color.
async function loadWishlist() {
  try {
    const [products, likedArray] = await Promise.all([api('/products'), refreshWishCount()]);
    const selected = new Set(likedArray);
    grid.replaceChildren();
    for (const product of products) {
      for (const variant of product.variants) {
        if (selected.has(variant.id)) {
          grid.append(productCard(product, selected, variant.id, loadWishlist));
        }
      }
    }
    if (!likedArray.length) grid.append(emptyState('Your wishlist is empty',
      'Browse products and tap the heart to collect favourites.', '/products', 'Explore products'));
  } catch (error) { grid.replaceChildren(emptyState('Cannot load wishlist', error.message)); }
}
loadWishlist();
