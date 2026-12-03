import { api, sendJson } from './api.js';
import { element, emptyState, toast } from './app.js';

// Keep logical canvas coordinates fixed so designs open at every screen width.
const CANVAS_WIDTH = 1000;
const CANVAS_HEIGHT = 600;
const shell = document.querySelector('#canvas-shell');
const status = document.querySelector('#canvas-status');
const roomPicker = document.querySelector('#room-template');
const nameInput = document.querySelector('#design-name');
const colorPicker = document.querySelector('#selected-color');
const productPanel = document.querySelector('#editor-products');
const params = new URLSearchParams(window.location.search);
const requestedEdit = Number(params.get('edit'));
let editingId = Number.isSafeInteger(requestedEdit) && requestedEdit > 1 ? requestedEdit : null;
const requestedAdd = Number(params.get('add'));
let products = [];
let templates = [];
let variants = new Map();
let variantProducts = new Map();
let selectedNode = null;
let stage, layer, controlsLayer, transformer;
let saveTimeout = null;
let saveSequence = Promise.resolve();

// Show clear feedback without interrupting the user while arranging objects.
function note(message) { status.textContent = message; }

// Fit Konva's visual dimensions to the container without changing stored positions.
function resizeCanvas() {
  if (!stage) return;
  const width = Math.max(1, shell.clientWidth);
  const scale = width / CANVAS_WIDTH;
  stage.width(width);
  stage.height(CANVAS_HEIGHT * scale);
  stage.scale({ x: scale, y: scale });
  // Keep resize and rotation controls easy to hit at every viewport width.
  transformer.anchorSize(22 / scale);
  transformer.rotateAnchorOffset(36 / scale);
  transformer.forceUpdate();
  stage.batchDraw();
}

// Initialize one draggable layer and a shared Transformer for selected items.
function createStage() {
  stage = new window.Konva.Stage({ container: 'konva-container', width: CANVAS_WIDTH, height: CANVAS_HEIGHT });
  layer = new window.Konva.Layer();
  // Controls sit on a separate top layer so products cannot cover resize handles.
  controlsLayer = new window.Konva.Layer();
  stage.add(layer);
  stage.add(controlsLayer);
  transformer = new window.Konva.Transformer({
    rotateEnabled: true, keepRatio: false, flipEnabled: false,
    enabledAnchors: ['top-left', 'top-right', 'bottom-left', 'bottom-right'],
    // Compare against logical minimum item dimensions, accounting for stage zoom.
    boundBoxFunc: (oldBox, newBox) =>
      Math.abs(newBox.width) < 20 * stage.scaleX() || Math.abs(newBox.height) < 20 * stage.scaleY()
        ? oldBox : newBox,
  });
  controlsLayer.add(transformer);
  // Select and start dragging when Konva misses an item but its bounds contain the pointer.
  // A geometry-only selection cannot start Konva's built-in drag on its own.
  stage.on('mousedown touchstart', event => {
    if (event.target !== stage) return;
    const missedItem = findItemAtPointer();
    if (missedItem) {
      selectItem(missedItem);
      missedItem.startDrag();
    } else {
      selectItem(null);
    }
  });
  resizeCanvas();
  new ResizeObserver(resizeCanvas).observe(shell);
}

// Detect items geometrically if Konva's hit canvas misses an SVG or invisible shape.
function findItemAtPointer() {
  const pointer = stage.getPointerPosition();
  if (!pointer) return null;
  const items = layer.find('.furniture-item');
  // Check last-painted items first, matching the visible stacking order.
  for (let index = items.length - 1; index >= 0; index--) {
    const node = items[index];
    const local = node.getAbsoluteTransform().copy().invert().point(pointer);
    const image = productImage(node);
    if (image && local.x >= 0 && local.x <= image.width()
        && local.y >= 0 && local.y <= image.height()) return node;
  }
  return null;
}

// Select the image and load its available colors into the inspector.
function selectItem(node) {
  // Avoid reattaching a Transformer to the same object during pointerdown or drag.
  if (selectedNode === node) return;
  selectedNode = node;
  transformer.nodes(node ? [node] : []);
  colorPicker.replaceChildren();
  if (!node) {
    colorPicker.append(element('option', '', 'Select an item'));
    colorPicker.disabled = true;
    controlsLayer.batchDraw();
    return;
  }
  const product = variantProducts.get(node.getAttr('variantId'));
  if (!product) return;
  // Do not reorder nodes here: moving the target during mousedown can interrupt drag.
  note(`${product.name} selected · Drag or resize using the corner handles.`);
  for (const variant of product.variants) {
    const option = element('option', '', variant.color);
    option.value = variant.id;
    colorPicker.append(option);
  }
  colorPicker.value = String(node.getAttr('variantId'));
  colorPicker.disabled = false;
  controlsLayer.batchDraw();
}

// Read an image path from the database-backed variant list.
function loadProductImage(path) {
  return new Promise((resolve, reject) => {
    const image = new Image();
    image.onload = () => resolve(image);
    image.onerror = () => reject(new Error('Unable to load product image.'));
    image.src = path;
  });
}

// Return the visible image within a product group for size and colour updates.
function productImage(node) {
  return node.findOne('.product-image');
}

// Keep the hit rectangle aligned with the image after a resize.
function normalizeProductSize(node) {
  const visual = productImage(node);
  const area = node.findOne('.product-hit-area');
  const width = Math.max(20, visual.width() * node.scaleX());
  const height = Math.max(20, visual.height() * node.scaleY());
  visual.size({ width, height });
  area.size({ width, height });
  node.scale({ x: 1, y: 1 });
  transformer.forceUpdate();
  layer.batchDraw();
  controlsLayer.batchDraw();
}

// Create each product as a draggable group with a reliable, invisible click target.
async function addItem(variantId, position = null, existing = null, restoring = false) {
  const variant = variants.get(Number(variantId));
  const product = variantProducts.get(Number(variantId));
  if (!variant || !product) throw new Error('Unknown kitchen product.');
  const image = await loadProductImage(variant.image_path);
  const count = layer.find('.furniture-item').length;
  if (!restoring && count >= 60) throw new Error('A kitchen can contain at most 60 items.');
  const width = existing?.width ?? product.canvas_width;
  const height = existing?.height ?? product.canvas_height;
  const node = new window.Konva.Group({
    name: 'furniture-item', draggable: true,
    x: existing?.x ?? position?.x ?? 150 + (count % 6) * 24,
    y: existing?.y ?? position?.y ?? 120 + (count % 5) * 20,
    rotation: existing?.rotation ?? 0,
  });
  node.setAttr('variantId', Number(variantId));

  // Put a near-transparent standard shape behind the image for normal Konva hit testing.
  // Unlike a geometry-only fallback, the shape starts native Group dragging on pointerdown.
  const hitArea = new window.Konva.Rect({
    name: 'product-hit-area', x: 0, y: 0, width, height,
    fill: '#ffffff', opacity: 0.01, listening: true,
  });
  // Only the hit rectangle handles pointer input; the original SVG draws above it.
  const visual = new window.Konva.Image({
    image, name: 'product-image', width, height, listening: false,
  });
  node.add(hitArea);
  node.add(visual);
  // Make it obvious when the product's normal hit region is interactive.
  hitArea.on('mouseenter', () => { stage.container().style.cursor = 'move'; });
  hitArea.on('mouseleave', () => { stage.container().style.cursor = 'default'; });
  // Select on pointer press rather than waiting for a click after dragging.
  node.on('mousedown touchstart', () => selectItem(node));
  node.on('dragend', changed);
  node.on('transformend', () => { normalizeProductSize(node); changed(); });
  layer.add(node);
  selectItem(node);
  layer.batchDraw();
  if (!restoring) changed();
  return node;
}

// Keep the HTML room photo behind Konva's transparent interactive layer.
function setRoom(id, markAsChanged = true) {
  const room = templates.find(template => template.id === Number(id));
  if (!room) return;
  roomPicker.value = String(room.id);
  shell.style.backgroundImage = room.image_path ? `url("${room.image_path}")` : 'none';
  if (markAsChanged) changed();
}

// Convert all visible items into JSON that the Flask validator accepts.
function readDesign() {
  return {
    name: nameInput.value.trim() || 'Untitled kitchen',
    template_id: Number(roomPicker.value),
    items: layer.find('.furniture-item').map(node => ({
      variant_id: Number(node.getAttr('variantId')),
      x: Math.round(node.x() * 100) / 100,
      y: Math.round(node.y() * 100) / 100,
      width: Math.round(productImage(node).width() * 100) / 100,
      height: Math.round(productImage(node).height() * 100) / 100,
      rotation: Math.round(node.rotation() * 100) / 100,
    })),
  };
}

// Replace the stage contents when opening a gallery design or working draft.
async function restoreDesign(design) {
  selectItem(null);
  layer.find('.furniture-item').forEach(node => node.destroy());
  nameInput.value = design.name || 'Untitled kitchen';
  setRoom(design.template_id || 1, false);
  for (const item of design.items || []) {
    await addItem(item.variant_id, null, item, true);
  }
  selectItem(null);
  layer.batchDraw();
  controlsLayer.batchDraw();
  note(editingId ? 'Loaded saved design · Use Save Changes after editing.' : 'Draft loaded from MySQL.');
}

// Queue writes in order so slower draft requests cannot overwrite newer ones.
function writeDraft() {
  const snapshot = readDesign();
  const job = saveSequence.then(() => sendJson('/draft', 'PUT', snapshot));
  saveSequence = job.catch(() => {});
  return job;
}

// Auto-save draft changes after a short idle pause, without using localStorage.
function changed() {
  note(editingId ? 'Unsaved changes · Click Save Changes to update this design.' : 'Saving draft soon…');
  if (editingId) return;
  clearTimeout(saveTimeout);
  saveTimeout = setTimeout(async () => {
    try { await writeDraft(); note('Draft saved in MySQL.'); }
    catch (error) { note('Draft not saved.'); toast(error.message, true); }
  }, 800);
}

// Display only favourite color variants in the draggable product list.
function showWishlist(ids) {
  productPanel.replaceChildren();
  document.querySelector('#sidebar-count').textContent = ids.length;
  if (!ids.length) {
    productPanel.append(emptyState('No favourites yet', 'Heart a product in the catalogue, then return here.', '/products', 'Browse products'));
    return;
  }
  for (const variantId of ids) {
    const variant = variants.get(variantId);
    const product = variantProducts.get(variantId);
    if (!variant || !product) continue;
    const card = element('div', 'editor-product');
    card.draggable = true;
    card.title = 'Drag onto the canvas';
    card.addEventListener('dragstart', event => event.dataTransfer.setData('text/plain', String(variantId)));
    const image = element('img');
    image.src = variant.image_path;
    image.alt = '';
    const label = element('div', 'editor-product-details');
    label.append(element('strong', '', product.name), element('small', '', variant.color));
    const add = element('button', '', '+');
    add.title = `Add ${product.name}`;
    add.setAttribute('aria-label', `Add ${product.name} to canvas`);
    add.addEventListener('click', () => addItem(variantId).catch(error => toast(error.message, true)));
    card.append(image, label, add);
    productPanel.append(card);
  }
}

// Parse and place a dragged product at the pointer's logical canvas position.
shell.addEventListener('dragover', event => event.preventDefault());
shell.addEventListener('drop', event => {
  event.preventDefault();
  const variantId = Number(event.dataTransfer.getData('text/plain'));
  if (!variants.has(variantId)) return;
  const bounds = shell.getBoundingClientRect();
  const scale = bounds.width / CANVAS_WIDTH;
  addItem(variantId, { x: (event.clientX - bounds.left) / scale, y: (event.clientY - bounds.top) / scale })
    .catch(error => toast(error.message, true));
});

// Switch only the chosen item's image when a new color is selected.
colorPicker.addEventListener('change', async () => {
  if (!selectedNode) return;
  const nextVariant = variants.get(Number(colorPicker.value));
  if (!nextVariant) return;
  try {
    productImage(selectedNode).image(await loadProductImage(nextVariant.image_path));
    selectedNode.setAttr('variantId', nextVariant.id);
    layer.batchDraw();
    changed();
  } catch (error) { toast(error.message, true); }
});

// Rotate or remove only the currently selected item.
function rotateSelected(delta) {
  if (!selectedNode) return;
  selectedNode.rotation((selectedNode.rotation() + delta) % 360);
  layer.batchDraw();
  controlsLayer.batchDraw();
  changed();
}
function deleteSelected() {
  if (!selectedNode) return;
  const node = selectedNode;
  selectItem(null);
  node.destroy();
  layer.batchDraw();
  controlsLayer.batchDraw();
  changed();
}
document.querySelector('#rotate-left').addEventListener('click', () => rotateSelected(-15));
document.querySelector('#rotate-right').addEventListener('click', () => rotateSelected(15));
document.querySelector('#delete-item').addEventListener('click', deleteSelected);
document.addEventListener('keydown', event => {
  if (!['Backspace', 'Delete'].includes(event.key)) return;
  if (['INPUT', 'TEXTAREA', 'SELECT'].includes(document.activeElement?.tagName)) return;
  if (selectedNode) { event.preventDefault(); deleteSelected(); }
});

// Save a working draft explicitly even when editing an existing gallery record.
document.querySelector('#save-draft').addEventListener('click', async () => {
  clearTimeout(saveTimeout);
  try { await writeDraft(); note('Draft saved in MySQL.'); toast('Draft saved successfully.'); }
  catch (error) { toast(error.message, true); }
});

// Save a new gallery design or update the existing gallery record in MySQL.
document.querySelector('#save-design').addEventListener('click', async () => {
  clearTimeout(saveTimeout);
  const button = document.querySelector('#save-design');
  button.disabled = true;
  try {
    const design = readDesign();
    const response = editingId
      ? await sendJson(`/designs/${editingId}`, 'PUT', design)
      : await sendJson('/designs', 'POST', design);
    editingId = response.id;
    window.history.replaceState({}, '', `/canvas?edit=${editingId}`);
    button.textContent = 'Save Changes';
    note('Design saved to your gallery.');
    toast('Kitchen saved to My Gallery.');
  } catch (error) { toast(error.message, true); }
  finally { button.disabled = false; }
});

// Start a new blank working draft without deleting any gallery designs.
document.querySelector('#new-design').addEventListener('click', async () => {
  if (!window.confirm('Start a new layout? This will replace your working draft.')) return;
  clearTimeout(saveTimeout);
  editingId = null;
  window.history.replaceState({}, '', '/canvas');
  document.querySelector('#save-design').textContent = 'Save to Gallery';
  await restoreDesign({ name: 'Untitled kitchen', template_id: 1, items: [] });
  changed();
});
nameInput.addEventListener('input', changed);
roomPicker.addEventListener('change', () => setRoom(Number(roomPicker.value)));

// Validate kitchen photo uploads in Flask and store their room-template paths in MySQL.
document.querySelector('#room-upload').addEventListener('change', async event => {
  const file = event.target.files[0];
  if (!file) return;
  const form = new FormData();
  form.append('image', file);
  try {
    const room = await api('/room-templates/upload', { method: 'POST', body: form });
    templates.push(room);
    const option = element('option', '', room.name);
    option.value = room.id;
    roomPicker.append(option);
    setRoom(room.id);
    toast('Kitchen photo added to your room templates.');
  } catch (error) { toast(error.message, true); }
  event.target.value = '';
});

// Load the database-backed catalogue, rooms, wishlist and saved design once.
async function initialize() {
  if (!window.Konva) { note('Unable to load Konva.js. Check your internet connection.'); return; }
  try {
    const [catalogue, rooms, wished, design] = await Promise.all([
      api('/products'), api('/room-templates'), api('/wishlist'),
      editingId ? api(`/designs/${editingId}`) : api('/draft'),
    ]);
    products = catalogue;
    templates = rooms;
    for (const product of products) {
      for (const variant of product.variants) {
        variants.set(variant.id, variant);
        variantProducts.set(variant.id, product);
      }
    }
    for (const room of templates) {
      const option = element('option', '', room.name);
      option.value = room.id;
      roomPicker.append(option);
    }
    createStage();
    showWishlist(wished);
    await restoreDesign(design);
    if (editingId) document.querySelector('#save-design').textContent = 'Save Changes';
    // A catalogue link can open the canvas and immediately place that product.
    if (Number.isSafeInteger(requestedAdd) && variants.has(requestedAdd)) await addItem(requestedAdd);
  } catch (error) { note(`Cannot open kitchen canvas: ${error.message}`); toast(error.message, true); }
}
// Confirm the updated canvas script is in use when checking the browser console.
console.info('[MyKitchenSpace] Canvas interaction fix v4 loaded');

// Wait for the external Konva script before requesting any canvas data.
window.addEventListener('load', initialize, { once: true });
