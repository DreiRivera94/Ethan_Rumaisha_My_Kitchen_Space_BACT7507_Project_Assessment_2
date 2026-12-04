-- MyKitchenSpace: clean single-user MySQL 8+ schema. Run once in MySQL Workbench.
CREATE DATABASE IF NOT EXISTS mykitchenspace;

USE mykitchenspace;

-- Room backgrounds are reusable records; uploads become new templates.
CREATE TABLE IF NOT EXISTS room_templates (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(90) NOT NULL,
  image_path VARCHAR(255) DEFAULT NULL,
  is_custom BOOLEAN NOT NULL DEFAULT FALSE
) ENGINE=InnoDB;

-- Products contain catalogue details and sensible default canvas dimensions.
CREATE TABLE IF NOT EXISTS products (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  slug VARCHAR(80) NOT NULL UNIQUE,
  name VARCHAR(110) NOT NULL,
  category VARCHAR(60) NOT NULL,
  description VARCHAR(255) NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  canvas_width SMALLINT UNSIGNED NOT NULL,
  canvas_height SMALLINT UNSIGNED NOT NULL
) ENGINE=InnoDB;

-- Variants reference one canonical on-disk SVG file for both catalogue and canvas.
CREATE TABLE IF NOT EXISTS product_variants (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  product_id INT UNSIGNED NOT NULL,
  color VARCHAR(30) NOT NULL,
  image_path VARCHAR(255) NOT NULL,
  UNIQUE KEY uq_variant_color (product_id, color),
  CONSTRAINT fk_variant_product FOREIGN KEY (product_id)
    REFERENCES products(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- A wishlist entry refers to one selected color of a product.
CREATE TABLE IF NOT EXISTS wishlist (
  variant_id INT UNSIGNED PRIMARY KEY,
  added_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_wishlist_variant FOREIGN KEY (variant_id)
    REFERENCES product_variants(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Design ID 1 is the working draft; all remaining records are saved designs.
CREATE TABLE IF NOT EXISTS designs (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(80) NOT NULL,
  template_id INT UNSIGNED NOT NULL,
  is_draft BOOLEAN NOT NULL DEFAULT FALSE,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_design_room FOREIGN KEY (template_id)
    REFERENCES room_templates(id)
) ENGINE=InnoDB;

-- Each placed canvas object is a normalized record, not a JSON blob in JS.
CREATE TABLE IF NOT EXISTS design_items (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  design_id INT UNSIGNED NOT NULL,
  variant_id INT UNSIGNED NOT NULL,
  item_order SMALLINT UNSIGNED NOT NULL,
  x DECIMAL(9,2) NOT NULL,
  y DECIMAL(9,2) NOT NULL,
  width DECIMAL(9,2) NOT NULL,
  height DECIMAL(9,2) NOT NULL,
  rotation DECIMAL(8,2) NOT NULL DEFAULT 0,
  flipped BOOLEAN NOT NULL DEFAULT FALSE,
  KEY ix_design_items (design_id, item_order),
  CONSTRAINT fk_item_design FOREIGN KEY (design_id)
    REFERENCES designs(id) ON DELETE CASCADE,
  CONSTRAINT fk_item_variant FOREIGN KEY (variant_id)
    REFERENCES product_variants(id)
) ENGINE=InnoDB;

USE mykitchenspace;

SHOW TABLES;