import { api, sendJson } from './api.js';
import { element, emptyState, toast } from './app.js';
import { resizeFromCorner } from './canvas-math.js';

// Keep logical canvas coordinates fixed so designs open at every screen width.
const CANVAS_WIDTH = 1000;
const CANVAS_HEIGHT = 600;
const shell = document.querySelector('#canvas-shell');
const interactionLayer = document.querySelector('#canvas-interaction-layer');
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
let stage, layer;
const itemViews = new Map();
let saveTimeout = null;
let saveSequence = Promise.resolve();

// Show clear feedback without interrupting the user while arranging objects.
function note(message) { status.textContent = message; }

// Keep saved design coordinates stable while fitting both render and pointer layers.
function resizeCanvas() {
  if (!stage) return;
  const scale = Math.max(0.01, shell.clientWidth / CANVAS_WIDTH);
  stage.size({ width: shell.clientWidth, height: CANVAS_HEIGHT * scale });
  stage.scale({ x: scale, y: scale });
  for (const node of itemViews.keys()) positionItemHitbox(node);
  stage.batchDraw();
}

// Render SVG products in Konva, but use browser pointer events for interaction.
// This avoids the separate Konva hit canvases that made some resize anchors unclickable.
function createStage() {
  stage = new window.Konva.Stage({
    container: 'konva-container', width: CANVAS_WIDTH, height: CANVAS_HEIGHT,
  });
  layer = new window.Konva.Layer({ listening: false });
  stage.add(layer);
  interactionLayer.addEventListener('pointerdown', event => {
    if (event.target === interactionLayer) selectItem(null);
  });
  resizeCanvas();
  new ResizeObserver(resizeCanvas).observe(shell);
}

// Translate item dimensions, position and rotation into a clickable HTML rectangle.
function positionItemHitbox(node) {
  const box = itemViews.get(node);
  if (!box) return;
  const scale = stage.scaleX();
  const visual = productImage(node);
  box.style.left = `${node.x() * scale}px`;
  box.style.top = `${node.y() * scale}px`;
  box.style.width = `${visual.width() * scale}px`;
  box.style.height = `${visual.height() * scale}px`;
  box.style.transform = `rotate(${node.rotation()}deg)`;
  box.style.setProperty('--counter-rotation', `${-node.rotation()}deg`);
}

// Draw four actual HTML buttons; pointer capture keeps dragging reliable across the canvas.
function updateSelection() {
  let order = 0;
  for (const [node, box] of itemViews) {
    const chosen = node === selectedNode;
    box.classList.toggle('selected', chosen);
    box.style.zIndex = chosen ? '100' : String(++order);
    box.replaceChildren();
    if (!chosen) continue;
    for (const corner of ['top-left', 'top-right', 'bottom-left', 'bottom-right']) {
      const anchor = document.createElement('button');
      anchor.type = 'button';
      anchor.className = `canvas-resize-anchor ${corner}`;
      anchor.setAttribute('aria-label', `Resize ${corner.replace('-', ' ')} corner`);
      anchor.title = `Resize from ${corner.replace('-', ' ')}`;
      anchor.addEventListener('pointerdown', event => startResize(event, node, corner));
      box.append(anchor);
    }
    // Preserve the original mouse-driven rotation handle above the selection box.
    const rotate = document.createElement('button');
    rotate.type = 'button';
    rotate.className = 'canvas-rotate-handle';
    rotate.setAttribute('aria-label', 'Drag to rotate selected product');
    rotate.title = 'Drag to rotate';
    rotate.addEventListener('pointerdown', event => startRotation(event, node));
    box.append(rotate);
  }
}

// Select a product once and populate its colour choices from the database catalogue.
function selectItem(node) {
  if (selectedNode === node) return;
  selectedNode = node;
  colorPicker.replaceChildren();
  if (!node) {
    colorPicker.append(element('option', '', 'Select an item'));
    colorPicker.disabled = true;
    note('Choose a product to drag, resize, rotate, or flip.');
    updateSelection();
    return;
  }
  const product = variantProducts.get(node.getAttr('variantId'));
  if (product) {
    note(`${product.name} selected · Drag the product or use any corner handle to resize.`);
    for (const variant of product.variants) {
      const option = element('option', '', variant.color);
      option.value = variant.id;
      colorPicker.append(option);
    }
    colorPicker.value = String(node.getAttr('variantId'));
  }
  colorPicker.disabled = !product;
  updateSelection();
}

// Start moving a selected product using pointer capture, not Konva's SVG hit map.
function startItemDrag(event, node) {
  if (event.button !== 0 && event.pointerType !== 'touch') return;
  if (event.target.closest('.canvas-resize-anchor, .canvas-rotate-handle')) return;
  event.preventDefault();
  selectItem(node);
  const box = itemViews.get(node);
  const from = { x: event.clientX, y: event.clientY, x0: node.x(), y0: node.y() };
  let moved = false;
  box.setPointerCapture(event.pointerId);
  const move = next => {
    const scale = stage.scaleX();
    const dx = (next.clientX - from.x) / scale;
    const dy = (next.clientY - from.y) / scale;
    if (Math.abs(dx) + Math.abs(dy) > 0.1) moved = true;
    node.position({
      x: Math.max(-1000, Math.min(2000, from.x0 + dx)),
      y: Math.max(-1000, Math.min(1500, from.y0 + dy)),
    });
    positionItemHitbox(node);
    layer.batchDraw();
  };
  const finish = () => {
    box.removeEventListener('pointermove', move);
    box.removeEventListener('pointerup', finish);
    box.removeEventListener('pointercancel', finish);
    if (moved) changed();
  };
  box.addEventListener('pointermove', move);
  box.addEventListener('pointerup', finish);
  box.addEventListener('pointercancel', finish);
}

// Resize with the opposite corner pinned, regardless of rotation or viewport width.
function startResize(event, node, corner) {
  if (event.button !== 0 && event.pointerType !== 'touch') return;
  event.preventDefault();
  event.stopPropagation();
  const anchor = event.currentTarget;
  const visual = productImage(node);
  const before = {
    x: node.x(), y: node.y(), width: visual.width(), height: visual.height(),
    rotation: node.rotation(), px: event.clientX, py: event.clientY,
  };
  let moved = false;
  anchor.setPointerCapture(event.pointerId);
  const move = next => {
    next.preventDefault();
    const scale = stage.scaleX();
    const dx = (next.clientX - before.px) / scale;
    const dy = (next.clientY - before.py) / scale;
    const size = resizeFromCorner(before, corner, dx, dy);
    if (Math.abs(dx) + Math.abs(dy) > 0.1) moved = true;
    node.position({ x: size.x, y: size.y });
    visual.size({ width: size.width, height: size.height });
    applyFlip(node);
    positionItemHitbox(node);
    layer.batchDraw();
  };
  const finish = () => {
    anchor.removeEventListener('pointermove', move);
    anchor.removeEventListener('pointerup', finish);
    anchor.removeEventListener('pointercancel', finish);
    if (moved) changed();
  };
  anchor.addEventListener('pointermove', move);
  anchor.addEventListener('pointerup', finish);
  anchor.addEventListener('pointercancel', finish);
}

// Compute the product centre in logical world coordinates, including rotation.
function productCenter(node) {
  const visual = productImage(node);
  const radians = node.rotation() * Math.PI / 180;
  const dx = visual.width() / 2;
  const dy = visual.height() / 2;
  return {
    x: node.x() + dx * Math.cos(radians) - dy * Math.sin(radians),
    y: node.y() + dx * Math.sin(radians) + dy * Math.cos(radians),
  };
}

// Rotate around a fixed centre instead of making the product jump around its origin.
function setProductRotation(node, angle, centre = productCenter(node)) {
  const visual = productImage(node);
  const radians = angle * Math.PI / 180;
  const dx = visual.width() / 2;
  const dy = visual.height() / 2;
  node.rotation(((angle + 180) % 360 + 360) % 360 - 180);
  node.position({
    x: centre.x - dx * Math.cos(radians) + dy * Math.sin(radians),
    y: centre.y - dx * Math.sin(radians) - dy * Math.cos(radians),
  });
  positionItemHitbox(node);
  layer.batchDraw();
}

// A fifth, round HTML handle retains direct rotation by dragging with the mouse.
function startRotation(event, node) {
  if (event.button !== 0 && event.pointerType !== 'touch') return;
  event.preventDefault();
  event.stopPropagation();
  const handle = event.currentTarget;
  const centre = productCenter(node);
  const bounds = shell.getBoundingClientRect();
  const toWorld = e => ({
    x: (e.clientX - bounds.left) / stage.scaleX(),
    y: (e.clientY - bounds.top) / stage.scaleX(),
  });
  const from = toWorld(event);
  const start = Math.atan2(from.y - centre.y, from.x - centre.x);
  const initialAngle = node.rotation();
  let moved = false;
  handle.setPointerCapture(event.pointerId);
  const move = next => {
    next.preventDefault();
    const point = toWorld(next);
    const angle = Math.atan2(point.y - centre.y, point.x - centre.x);
    const delta = (angle - start) * 180 / Math.PI;
    if (Math.abs(delta) > 0.1) moved = true;
    setProductRotation(node, initialAngle + delta, centre);
  };
  const finish = () => {
    handle.removeEventListener('pointermove', move);
    handle.removeEventListener('pointerup', finish);
    handle.removeEventListener('pointercancel', finish);
    if (moved) changed();
  };
  handle.addEventListener('pointermove', move);
  handle.addEventListener('pointerup', finish);
  handle.addEventListener('pointercancel', finish);
}

// Provide a normal rectangular mouse target even for transparent SVG margins.
function createItemHitbox(node) {
  const box = document.createElement('div');
  box.className = 'canvas-item-hitbox';
  box.setAttribute('aria-label', 'Kitchen product; drag to move');
  box.addEventListener('pointerdown', event => startItemDrag(event, node));
  interactionLayer.append(box);
  itemViews.set(node, box);
  positionItemHitbox(node);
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

// Get the image shape from each render-only Konva product group.
function productImage(node) { return node.findOne('.product-image'); }

// Flip within the product frame without changing its position or bounding box.
function applyFlip(node) {
  const visual = productImage(node);
  const flipped = Boolean(node.getAttr('flipped'));
  visual.scaleX(flipped ? -1 : 1);
  visual.x(flipped ? visual.width() : 0);
}

// Create one product and its corresponding reliable HTML pointer target.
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
    name: 'furniture-item', listening: false,
    x: existing?.x ?? position?.x ?? 150 + (count % 6) * 24,
    y: existing?.y ?? position?.y ?? 120 + (count % 5) * 20,
    rotation: existing?.rotation ?? 0,
  });
  node.setAttr('variantId', Number(variantId));
  node.setAttr('flipped', Boolean(existing?.flipped));
  node.add(new window.Konva.Image({
    image, name: 'product-image', width, height, listening: false,
  }));
  applyFlip(node);
  layer.add(node);
  createItemHitbox(node);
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
      flipped: Boolean(node.getAttr('flipped')),
    })),
  };
}

// Replace the stage contents when opening a gallery design or working draft.
async function restoreDesign(design) {
  selectItem(null);
  layer.find('.furniture-item').forEach(node => node.destroy());
  itemViews.forEach(box => box.remove());
  itemViews.clear();
  nameInput.value = design.name || 'Untitled kitchen';
  setRoom(design.template_id || 1, false);
  for (const item of design.items || []) {
    await addItem(item.variant_id, null, item, true);
  }
  selectItem(null);
  layer.batchDraw();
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

// Keep rotation, flipping and deletion limited to the selected product.
function rotateSelected(delta) {
  if (!selectedNode) return;
  setProductRotation(selectedNode, selectedNode.rotation() + delta);
  changed();
}
function flipSelected() {
  if (!selectedNode) return;
  selectedNode.setAttr('flipped', !Boolean(selectedNode.getAttr('flipped')));
  applyFlip(selectedNode);
  layer.batchDraw();
  changed();
}
function deleteSelected() {
  if (!selectedNode) return;
  const node = selectedNode;
  selectItem(null);
  itemViews.get(node)?.remove();
  itemViews.delete(node);
  node.destroy();
  layer.batchDraw();
  changed();
}
document.querySelector('#rotate-left').addEventListener('click', () => rotateSelected(-15));
document.querySelector('#rotate-right').addEventListener('click', () => rotateSelected(15));
document.querySelector('#flip-horizontal').addEventListener('click', flipSelected);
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
console.info('[MyKitchenSpace] Canvas pointer controls and horizontal flip loaded');

// Wait for the external Konva script before requesting any canvas data.
window.addEventListener('load', initialize, { once: true });
