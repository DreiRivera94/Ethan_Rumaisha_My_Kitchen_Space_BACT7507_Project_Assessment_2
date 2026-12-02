import { api } from './api.js';
import { element, emptyState, toast } from './app.js';

const grid = document.querySelector('#gallery-grid');

// Read saved designs with their room background and item count from MySQL.
async function loadDesigns() {
  try {
    const designs = await api('/designs');
    grid.replaceChildren();
    if (!designs.length) {
      grid.append(emptyState('No saved designs yet',
        'Open the kitchen canvas, add a few pieces, and save your first layout.', '/canvas', 'Create a kitchen'));
      return;
    }
    for (const design of designs) grid.append(designCard(design));
  } catch (error) { grid.replaceChildren(emptyState('Cannot load gallery', error.message)); }
}

// Build gallery cards safely using DOM nodes, not dynamic HTML strings.
function designCard(design) {
  const card = element('article', 'design-card');
  const visual = element('div', 'design-preview');
  if (design.room_image) {
    const image = element('img');
    image.src = design.room_image;
    image.alt = `Room background for ${design.name}`;
    visual.append(image);
  } else visual.textContent = 'Blank kitchen design';
  const body = element('div', 'design-info');
  const title = element('h3', '', design.name);
  const date = new Date(design.updated_at.replace(' ', 'T')).toLocaleDateString('en-NZ');
  body.append(title, element('p', '', `${design.item_count} items · Last updated ${date}`));
  const actions = element('div', 'design-actions');
  const edit = element('a', 'button button-small', 'Open design');
  edit.href = `/canvas?edit=${design.id}`;
  const remove = element('button', 'button button-small button-danger', 'Delete');
  remove.type = 'button';
  remove.addEventListener('click', async () => {
    if (!window.confirm(`Delete "${design.name}" from your gallery?`)) return;
    try {
      await api(`/designs/${design.id}`, { method: 'DELETE' });
      toast('Kitchen design deleted.');
      loadDesigns();
    } catch (error) { toast(error.message, true); }
  });
  actions.append(edit, remove);
  body.append(actions);
  card.append(visual, body);
  return card;
}
loadDesigns();
