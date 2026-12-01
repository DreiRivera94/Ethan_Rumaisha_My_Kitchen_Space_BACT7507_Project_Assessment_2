-- MyKitchenSpace sample data: import after schema.sql (MySQL 8+).
-- Existing saved wishlist variants/design items are preserved by stable variant IDs.
USE mykitchenspace;

-- Load room templates (your uploaded kitchen images remain in the database).

INSERT INTO room_templates (id, name, image_path, is_custom)
VALUES
    (1, 'Blank room', NULL, 0)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), image_path=VALUES(image_path);

INSERT INTO room_templates (id, name, image_path, is_custom)
VALUES
    (2, 'Warm modern kitchen', '/static/assets/backgrounds/1.webp', 0)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), image_path=VALUES(image_path);

INSERT INTO room_templates (id, name, image_path, is_custom)
VALUES
    (3, 'Light oak interior', '/static/assets/backgrounds/2.webp', 0)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), image_path=VALUES(image_path);

INSERT INTO room_templates (id, name, image_path, is_custom)
VALUES
    (4, 'Open-plan kitchen', '/static/assets/backgrounds/3.webp', 0)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), image_path=VALUES(image_path);

INSERT INTO room_templates (id, name, image_path, is_custom)
VALUES
    (5, 'Soft contemporary kitchen', '/static/assets/backgrounds/4.webp', 0)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), image_path=VALUES(image_path);

INSERT INTO room_templates (id, name, image_path, is_custom)
VALUES
    (6, 'Classic neutral kitchen', '/static/assets/backgrounds/5.webp', 0)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), image_path=VALUES(image_path);

-- Every product owns one or more color variants, all using one canonical SVG folder.
-- The basket is product 28; variant IDs 59 (Brown), 60 (Black), 61 (White).

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (1, 'coffee-mug-1', 'Morning Ceramic Mug', 'Tableware', 'A comfortable mug for coffee, tea, and daily kitchen rituals.', 18.00, 120, 115)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (1, 1, 'Black', '/static/assets/products/coffee_mug_1_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (2, 1, 'White', '/static/assets/products/coffee_mug_1_white.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (2, 'coffee-mug-2', 'Everyday Color Mug', 'Tableware', 'A comfortable mug for coffee, tea, and daily kitchen rituals.', 22.00, 120, 115)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (3, 2, 'Blue', '/static/assets/products/coffee_mug_2_blue.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (4, 2, 'Red', '/static/assets/products/coffee_mug_2_red.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (3, 'coffee-mug-3', 'Hearth Stoneware Mug', 'Tableware', 'A comfortable mug for coffee, tea, and daily kitchen rituals.', 25.00, 120, 115)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (5, 3, 'Brown', '/static/assets/products/coffee_mug_3_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (6, 3, 'Pink', '/static/assets/products/coffee_mug_3_pink.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (4, 'cooking-pot-1', 'Stockpot with Lid', 'Cookware', 'A versatile pot for soups, stews, and family-sized cooking.', 99.00, 155, 140)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (7, 4, 'Silver', '/static/assets/products/cooking_pot_1_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (5, 'cooking-pot-2', 'Homestead Cooking Pot', 'Cookware', 'A versatile pot for soups, stews, and family-sized cooking.', 119.00, 155, 140)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (8, 5, 'Black', '/static/assets/products/cooking_pot_2_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (6, 'cookware-set-1', 'Essential Cookware Collection', 'Cookware', 'A coordinated set of cooking essentials for day-to-day meal preparation.', 269.00, 210, 160)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (9, 6, 'Brown', '/static/assets/products/cookware_set_1_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (10, 6, 'Grey', '/static/assets/products/cookware_set_1_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (7, 'counter-1', 'Oakline Kitchen Island', 'Cabinets & Counters', 'Versatile worktop space and storage for preparing meals and organizing essentials.', 899.00, 270, 170)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (11, 7, 'Black', '/static/assets/products/counter_1_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (12, 7, 'Brown', '/static/assets/products/counter_1_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (13, 7, 'Grey', '/static/assets/products/counter_1_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (8, 'counter-2', 'Maple Prep Counter', 'Cabinets & Counters', 'Versatile worktop space and storage for preparing meals and organizing essentials.', 1099.00, 270, 170)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (14, 8, 'Black', '/static/assets/products/counter_2_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (15, 8, 'Brown', '/static/assets/products/counter_2_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (16, 8, 'Grey', '/static/assets/products/counter_2_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (9, 'counter-3', 'Forma Base Cabinet', 'Cabinets & Counters', 'Versatile worktop space and storage for preparing meals and organizing essentials.', 679.00, 270, 170)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (17, 9, 'Black', '/static/assets/products/counter_3_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (18, 9, 'Brown', '/static/assets/products/counter_3_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (19, 9, 'Grey', '/static/assets/products/counter_3_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (10, 'counter-4', 'Studio Storage Counter', 'Cabinets & Counters', 'Versatile worktop space and storage for preparing meals and organizing essentials.', 749.00, 270, 170)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (20, 10, 'Black', '/static/assets/products/counter_4_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (21, 10, 'Brown', '/static/assets/products/counter_4_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (22, 10, 'Grey', '/static/assets/products/counter_4_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (11, 'dining-chair-1', 'Mira Dining Chair', 'Dining Furniture', 'Comfortable everyday seating with a versatile dining-room silhouette.', 129.00, 155, 190)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (23, 11, 'Black', '/static/assets/products/dining_chair_1_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (24, 11, 'Brown', '/static/assets/products/dining_chair_1_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (25, 11, 'Grey', '/static/assets/products/dining_chair_1_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (12, 'dining-chair-2', 'Solstice Side Chair', 'Dining Furniture', 'Comfortable everyday seating with a versatile dining-room silhouette.', 159.00, 155, 190)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (26, 12, 'Black', '/static/assets/products/dining_chair_2_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (27, 12, 'Brown', '/static/assets/products/dining_chair_2_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (28, 12, 'Grey', '/static/assets/products/dining_chair_2_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (13, 'dining-chair-3', 'Wren Upholstered Chair', 'Dining Furniture', 'Comfortable everyday seating with a versatile dining-room silhouette.', 199.00, 155, 190)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (29, 13, 'Black', '/static/assets/products/dining_chair_3_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (30, 13, 'Brown', '/static/assets/products/dining_chair_3_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (31, 13, 'Grey', '/static/assets/products/dining_chair_3_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (14, 'dining-chair-4', 'Curve Dining Seat', 'Dining Furniture', 'Comfortable everyday seating with a versatile dining-room silhouette.', 119.00, 155, 190)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (32, 14, 'Black', '/static/assets/products/dining_chair_4_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (33, 14, 'Brown', '/static/assets/products/dining_chair_4_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (34, 14, 'Grey', '/static/assets/products/dining_chair_4_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (15, 'dining-table-1', 'Haven Rectangular Table', 'Dining Furniture', 'A practical gathering place for shared meals and everyday conversations.', 499.00, 280, 155)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (35, 15, 'Black', '/static/assets/products/dining_table_1_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (36, 15, 'Brown', '/static/assets/products/dining_table_1_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (37, 15, 'Grey', '/static/assets/products/dining_table_1_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (16, 'dining-table-2', 'Nordic Family Dining Table', 'Dining Furniture', 'A practical gathering place for shared meals and everyday conversations.', 649.00, 280, 155)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (38, 16, 'Black', '/static/assets/products/dining_table_2_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (39, 16, 'Brown', '/static/assets/products/dining_table_2_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (40, 16, 'Grey', '/static/assets/products/dining_table_2_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (17, 'dining-table-3', 'Arc Timber Table', 'Dining Furniture', 'A practical gathering place for shared meals and everyday conversations.', 849.00, 280, 155)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (41, 17, 'Black', '/static/assets/products/dining_table_3_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (42, 17, 'Brown', '/static/assets/products/dining_table_3_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (43, 17, 'Grey', '/static/assets/products/dining_table_3_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (18, 'dining-table-4', 'Willow Compact Table', 'Dining Furniture', 'A practical gathering place for shared meals and everyday conversations.', 379.00, 280, 155)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (44, 18, 'Black', '/static/assets/products/dining_table_4_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (45, 18, 'Brown', '/static/assets/products/dining_table_4_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (46, 18, 'Grey', '/static/assets/products/dining_table_4_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (19, 'dishwasher-1', 'Clearflow Built-In Dishwasher', 'Dishwashing', 'Easy-care dish cleaning with a simple modern front.', 899.00, 165, 210)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (47, 19, 'Black', '/static/assets/products/dishwasher_1_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (48, 19, 'Silver', '/static/assets/products/dishwasher_1_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (20, 'dishwasher-2', 'QuietWash Dishwasher', 'Dishwashing', 'Easy-care dish cleaning with a simple modern front.', 1099.00, 165, 210)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (49, 20, 'Black', '/static/assets/products/dishwasher_2_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (50, 20, 'Silver', '/static/assets/products/dishwasher_2_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (21, 'espresso-machine-1', 'Barista Home Espresso Machine', 'Small Appliances', 'A countertop coffee station for café-style moments at home.', 449.00, 155, 175)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (51, 21, 'Silver', '/static/assets/products/espresso_machine_1_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (22, 'espresso-machine-2', 'Morning Brew Coffee Maker', 'Small Appliances', 'A countertop coffee station for café-style moments at home.', 379.00, 155, 175)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (52, 22, 'Silver', '/static/assets/products/espresso_machine_2_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (23, 'faucet-1', 'Arc Pull-Down Kitchen Tap', 'Fixtures', 'A sleek water fixture with a curved spout for busy prep areas.', 189.00, 110, 185)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (53, 23, 'Black', '/static/assets/products/faucet_1_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (54, 23, 'Silver', '/static/assets/products/faucet_1_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (24, 'flower-pot-1', 'Lively Green Planter', 'Décor & Storage', 'A decorative accent that adds a touch of greenery to the kitchen.', 29.00, 140, 165)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (55, 24, 'Standard', '/static/assets/products/flower_pot_1.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (25, 'flower-pot-2', 'Terra Ceramic Flower Pot', 'Décor & Storage', 'A decorative accent that adds a touch of greenery to the kitchen.', 49.00, 140, 165)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (56, 25, 'Standard', '/static/assets/products/flower_pot_2.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (26, 'flower-pot-3', 'Leafy Countertop Planter', 'Décor & Storage', 'A decorative accent that adds a touch of greenery to the kitchen.', 59.00, 140, 165)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (57, 26, 'Standard', '/static/assets/products/flower_pot_3.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (27, 'flower-pot-4', 'Morning Bloom Vase', 'Décor & Storage', 'A decorative accent that adds a touch of greenery to the kitchen.', 69.00, 140, 165)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (58, 27, 'Standard', '/static/assets/products/flower_pot_4.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (28, 'fruit-basket-1', 'Woven Harvest Basket', 'Décor & Storage', 'A light decorative storage piece for fresh fruit or tabletop display.', 39.00, 145, 125)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (59, 28, 'Brown', '/static/assets/products/fruit_basket_1_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (60, 28, 'Black', '/static/assets/products/fruit_basket_1_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (61, 28, 'White', '/static/assets/products/fruit_basket_1_white.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (31, 'frying-pan-1', 'Classic Frypan', 'Cookware', 'A practical frying pan for stovetop meals and quick recipes.', 65.00, 185, 110)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (62, 31, 'Silver', '/static/assets/products/frying_pan_1_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (32, 'frying-pan-2', 'Everyday Nonstick Pan', 'Cookware', 'A practical frying pan for stovetop meals and quick recipes.', 85.00, 185, 110)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (63, 32, 'Black', '/static/assets/products/frying_pan_2_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (33, 'glass-1', 'Clear Drinking Glass', 'Tableware', 'Everyday drinkware with a timeless, easy-to-match profile.', 10.00, 100, 145)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (64, 33, 'Standard', '/static/assets/products/glass_1.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (34, 'glass-2', 'Tall Everyday Tumbler', 'Tableware', 'Everyday drinkware with a timeless, easy-to-match profile.', 13.00, 100, 145)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (65, 34, 'Standard', '/static/assets/products/glass_2.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (35, 'glass-3', 'Ripple Water Glass', 'Tableware', 'Everyday drinkware with a timeless, easy-to-match profile.', 15.00, 100, 145)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (66, 35, 'Standard', '/static/assets/products/glass_3.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (36, 'kettle-1', 'Morning Stainless Kettle', 'Small Appliances', 'An easy-to-use kettle that fits naturally on your kitchen countertop.', 79.00, 135, 155)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (67, 36, 'Silver', '/static/assets/products/kettle_1_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (37, 'kettle-2', 'Dusk Electric Kettle', 'Small Appliances', 'An easy-to-use kettle that fits naturally on your kitchen countertop.', 89.00, 135, 155)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (68, 37, 'Black', '/static/assets/products/kettle_2_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (38, 'kettle-3', 'Forma Water Kettle', 'Small Appliances', 'An easy-to-use kettle that fits naturally on your kitchen countertop.', 109.00, 135, 155)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (69, 38, 'Silver', '/static/assets/products/kettle_3_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (39, 'kettle-4', 'Studio Pour Kettle', 'Small Appliances', 'An easy-to-use kettle that fits naturally on your kitchen countertop.', 119.00, 135, 155)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (70, 39, 'Black', '/static/assets/products/kettle_4_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (40, 'knife-holder-set-1', 'Oakline Knife Block Set', 'Cookware', 'An organized countertop set for everyday kitchen cutting tools.', 149.00, 120, 170)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (71, 40, 'Brown', '/static/assets/products/knife_holder_set_1_brown.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (72, 40, 'Grey', '/static/assets/products/knife_holder_set_1_grey.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (41, 'mason-jar-1', 'Clear Pantry Mason Jar', 'Décor & Storage', 'Clear storage for dry ingredients, snacks, and pantry organization.', 12.00, 110, 155)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (73, 41, 'Standard', '/static/assets/products/mason_jar_1.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (42, 'mason-jar-2', 'Hearth Glass Storage Jar', 'Décor & Storage', 'Clear storage for dry ingredients, snacks, and pantry organization.', 16.00, 110, 155)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (74, 42, 'Standard', '/static/assets/products/mason_jar_2.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (43, 'mason-jar-3', 'Stackable Pantry Jar', 'Décor & Storage', 'Clear storage for dry ingredients, snacks, and pantry organization.', 19.00, 110, 155)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (75, 43, 'Standard', '/static/assets/products/mason_jar_3.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (44, 'microwave-1', 'QuickHeat Compact Microwave', 'Small Appliances', 'Convenient reheating and cooking for daily kitchen routines.', 179.00, 205, 145)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (76, 44, 'Black', '/static/assets/products/microwave_1_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (77, 44, 'Silver', '/static/assets/products/microwave_1_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (45, 'microwave-2', 'Metro Digital Microwave', 'Small Appliances', 'Convenient reheating and cooking for daily kitchen routines.', 229.00, 205, 145)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (78, 45, 'Black', '/static/assets/products/microwave_2_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (79, 45, 'Silver', '/static/assets/products/microwave_2_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (46, 'microwave-3', 'Haven Family Microwave', 'Small Appliances', 'Convenient reheating and cooking for daily kitchen routines.', 299.00, 205, 145)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (80, 46, 'Black', '/static/assets/products/microwave_3_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (81, 46, 'Silver', '/static/assets/products/microwave_3_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (47, 'oven-1', 'Hearth Built-In Oven', 'Cooking Appliances', 'Everyday cooking performance in a streamlined kitchen-friendly design.', 899.00, 170, 200)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (82, 47, 'Black', '/static/assets/products/oven_1_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (83, 47, 'Silver', '/static/assets/products/oven_1_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (48, 'oven-2', 'Essence Electric Oven', 'Cooking Appliances', 'Everyday cooking performance in a streamlined kitchen-friendly design.', 1149.00, 170, 200)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (84, 48, 'Black', '/static/assets/products/oven_2_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (85, 48, 'Silver', '/static/assets/products/oven_2_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (49, 'oven-3', 'Sierra Double Oven', 'Cooking Appliances', 'Everyday cooking performance in a streamlined kitchen-friendly design.', 1699.00, 170, 200)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (86, 49, 'Black', '/static/assets/products/oven_3_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (87, 49, 'Silver', '/static/assets/products/oven_3_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (50, 'oven-4', 'Linea Countertop Oven', 'Cooking Appliances', 'Everyday cooking performance in a streamlined kitchen-friendly design.', 599.00, 170, 200)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (88, 50, 'Black', '/static/assets/products/oven_4_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (89, 50, 'Silver', '/static/assets/products/oven_4_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (51, 'range-hood-1', 'Airline Canopy Range Hood', 'Ventilation', 'A neat ventilation accent designed to sit above the cooking zone.', 399.00, 250, 140)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (90, 51, 'Black', '/static/assets/products/range_hood_1_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (91, 51, 'Silver', '/static/assets/products/range_hood_1_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (52, 'range-hood-2', 'Breeze Wall Range Hood', 'Ventilation', 'A neat ventilation accent designed to sit above the cooking zone.', 549.00, 250, 140)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (92, 52, 'Black', '/static/assets/products/range_hood_2_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (93, 52, 'Silver', '/static/assets/products/range_hood_2_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (53, 'ref-1', 'Nordic Freestanding Fridge', 'Refrigeration', 'Reliable chilled storage with a clean front profile and easy-to-style finish.', 1399.00, 160, 240)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (94, 53, 'Black', '/static/assets/products/ref_1_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (95, 53, 'Silver', '/static/assets/products/ref_1_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (54, 'ref-2', 'Metro Two-Door Refrigerator', 'Refrigeration', 'Reliable chilled storage with a clean front profile and easy-to-style finish.', 1599.00, 160, 240)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (96, 54, 'Black', '/static/assets/products/ref_2_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (97, 54, 'Silver', '/static/assets/products/ref_2_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (55, 'ref-3', 'Haven Compact Refrigerator', 'Refrigeration', 'Reliable chilled storage with a clean front profile and easy-to-style finish.', 899.00, 160, 240)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (98, 55, 'Black', '/static/assets/products/ref_3_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (99, 55, 'Silver', '/static/assets/products/ref_3_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (56, 'ref-4', 'Vista Family Fridge', 'Refrigeration', 'Reliable chilled storage with a clean front profile and easy-to-style finish.', 1899.00, 160, 240)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (100, 56, 'Black', '/static/assets/products/ref_4_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (101, 56, 'Silver', '/static/assets/products/ref_4_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (57, 'sauce-pot-1', 'Everyday Saucepan', 'Cookware', 'Dependable cookware for sauces, grains, and smaller meals.', 59.00, 145, 115)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (102, 57, 'Silver', '/static/assets/products/sauce_pot_1_silver.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

INSERT INTO products (id, slug, name, category, description, price, canvas_width, canvas_height)
VALUES
    (58, 'sauce-pot-2', 'Classic Lidded Saucepan', 'Cookware', 'Dependable cookware for sauces, grains, and smaller meals.', 79.00, 145, 115)
ON DUPLICATE KEY UPDATE
    name=VALUES(name), category=VALUES(category), description=VALUES(description), price=VALUES(price), canvas_width=VALUES(canvas_width), canvas_height=VALUES(canvas_height);

INSERT INTO product_variants (id, product_id, color, image_path)
VALUES
    (103, 58, 'Black', '/static/assets/products/sauce_pot_2_black.svg')
ON DUPLICATE KEY UPDATE
    product_id=VALUES(product_id), color=VALUES(color), image_path=VALUES(image_path);

-- Keep the draft ID stable when rebuilding catalogue data.

INSERT INTO designs (id, name, template_id, is_draft)
VALUES
    (1, 'Untitled kitchen', 1, 1)
ON DUPLICATE KEY UPDATE
    id=id;

-- Optional verification queries (safe to re-run).
SELECT COUNT(*) AS total_products FROM products;
SELECT COUNT(*) AS total_variants FROM product_variants;
SELECT COUNT(*) AS total_rooms FROM room_templates;
SELECT id, product_id, color, image_path FROM product_variants WHERE id IN (59,60,61);
