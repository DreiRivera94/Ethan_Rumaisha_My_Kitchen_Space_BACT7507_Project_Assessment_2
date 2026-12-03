import { element, money, refreshWishCount, toast } from './app.js';
import { api, sendJson } from './api.js';

// Share product-card rendering across the home, browse and wishlist pages.
export function productCard(product, likedIds, preferredVariantId = null, afterChange = null) {
  const card = element('article', 'product-card');
  const visual = element('div', 'product-visual');
  const photo = element('img');
  photo.alt = product.name;
  photo.loading = 'lazy';
  const heart = element('button', 'heart', '♡');
  heart.type = 'button';
  heart.title = 'Save or remove this product';
  heart.setAttribute('aria-label', 'Toggle wishlist');
  visual.append(photo, heart);

  const info = element('div', 'product-info');
  info.append(element('p', 'eyebrow', product.category), element('h3', '', product.name),
    element('p', 'description', product.description), element('strong', 'price', money(product.price)));
  const actions = element('div', 'card-actions');
  const select = element('select');
  select.setAttribute('aria-label', `Select ${product.name} color`);
  for (const variant of product.variants) {
    const option = element('option', '', variant.color);
    option.value = variant.id;
    select.append(option);
  }
  const designButton = element('a', 'button button-small', 'Use in canvas');
  actions.append(select, designButton);
  info.append(actions);
  card.append(visual, info);

  // Update the image, button link and wishlist state when a color changes.
  function updateVariant() {
    const variant = product.variants.find(item => String(item.id) === select.value);
    if (!variant) return;
    photo.src = variant.image_path;
    designButton.href = `/canvas?add=${variant.id}`;
    const liked = likedIds.has(variant.id);
    heart.classList.toggle('liked', liked);
    heart.textContent = liked ? '♥' : '♡';
    heart.setAttribute('aria-pressed', String(liked));
    heart.setAttribute('aria-label', liked ? `Remove ${product.name} from wishlist` : `Save ${product.name} to wishlist`);
  }
  select.value = String(preferredVariantId || product.variants[0].id);
  select.addEventListener('change', updateVariant);
  updateVariant();

  // Persist each saved color through Flask, not localStorage.
  heart.addEventListener('click', async () => {
    const variantId = Number(select.value);
    heart.disabled = true;
    try {
      if (likedIds.has(variantId)) {
        await api(`/wishlist/${variantId}`, { method: 'DELETE' });
        likedIds.delete(variantId);
        toast('Removed from your wishlist.');
      } else {
        await sendJson('/wishlist', 'POST', { variant_id: variantId });
        likedIds.add(variantId);
        toast('Added to your wishlist.');
      }
      updateVariant();
      await refreshWishCount();
      if (afterChange) afterChange();
    } catch (error) {
      toast(error.message, true);
    } finally { heart.disabled = false; }
  });
  return card;
}
