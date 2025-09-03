# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_08_13_105204) do
  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "cart_items", force: :cascade do |t|
    t.integer "cart_id", null: false
    t.integer "product_id", null: false
    t.integer "quantity", null: false
    t.decimal "unit_price", precision: 10, scale: 2, null: false
    t.string "selected_color"
    t.string "selected_size"
    t.string "selected_material"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cart_id", "product_id"], name: "index_cart_items_on_cart_id_and_product_id"
    t.index ["cart_id"], name: "index_cart_items_on_cart_id"
    t.index ["product_id"], name: "index_cart_items_on_product_id"
  end

  create_table "carts", force: :cascade do |t|
    t.string "cart_id", null: false
    t.integer "user_id"
    t.string "status", default: "active", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cart_id"], name: "index_carts_on_cart_id", unique: true
    t.index ["status"], name: "index_carts_on_status"
    t.index ["updated_at"], name: "index_carts_on_updated_at"
    t.index ["user_id", "status"], name: "index_carts_on_user_id_and_status"
    t.index ["user_id"], name: "index_carts_on_user_id"
  end

  create_table "categories", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.boolean "is_active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["is_active"], name: "index_categories_on_is_active"
    t.index ["name"], name: "index_categories_on_name", unique: true
  end

  create_table "custom_product_requests", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.decimal "estimated_price", precision: 12, scale: 2
    t.string "status", default: "pending_review", null: false
    t.json "specifications"
    t.text "admin_notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.string "contact_email"
    t.string "contact_phone"
    t.index ["status"], name: "index_custom_product_requests_on_status"
    t.index ["user_id"], name: "index_custom_product_requests_on_user_id"
  end

  create_table "online_users", force: :cascade do |t|
    t.integer "user_id"
    t.string "session_id", null: false
    t.datetime "last_seen_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "user_agent"
    t.string "path"
    t.string "method"
    t.index ["last_seen_at"], name: "idx_online_users_last_seen"
    t.index ["user_id", "session_id"], name: "idx_online_users_user_session", unique: true
  end

  create_table "order_items", force: :cascade do |t|
    t.integer "order_id", null: false
    t.integer "product_id"
    t.integer "custom_product_request_id"
    t.string "item_type", null: false
    t.string "product_name", null: false
    t.integer "quantity", null: false
    t.decimal "unit_price", precision: 12, scale: 2, null: false
    t.decimal "total_price", precision: 12, scale: 2, null: false
    t.string "selected_color"
    t.string "selected_size"
    t.string "selected_material"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["custom_product_request_id"], name: "index_order_items_on_custom_product_request_id"
    t.index ["item_type"], name: "index_order_items_on_item_type"
    t.index ["order_id"], name: "index_order_items_on_order_id"
    t.index ["product_id"], name: "index_order_items_on_product_id"
    t.check_constraint "quantity > 0", name: "quantity_must_be_positive"
  end

  create_table "orders", force: :cascade do |t|
    t.string "order_number", limit: 20, null: false
    t.integer "user_id"
    t.string "customer_name", null: false
    t.string "customer_phone", null: false
    t.text "delivery_address", null: false
    t.decimal "total_amount", precision: 12, scale: 2, null: false
    t.string "status", default: "pending", null: false
    t.string "fulfillment_status", default: "unfulfilled", null: false
    t.string "payment_method", default: "cash_on_delivery"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_phone"], name: "index_orders_on_customer_phone"
    t.index ["order_number"], name: "index_orders_on_order_number", unique: true
    t.index ["status", "fulfillment_status"], name: "index_orders_on_status_and_fulfillment_status"
    t.index ["status"], name: "index_orders_on_status"
    t.index ["user_id"], name: "index_orders_on_user_id"
  end

  create_table "products", force: :cascade do |t|
    t.integer "category_id", null: false
    t.string "name", null: false
    t.text "description"
    t.decimal "price", precision: 10, scale: 2, null: false
    t.string "sku", null: false
    t.boolean "is_active", default: true, null: false
    t.boolean "is_featured", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "custom_product_request_id"
    t.index ["category_id"], name: "index_products_on_category_id"
    t.index ["custom_product_request_id"], name: "index_products_on_custom_product_request_id"
    t.index ["is_active"], name: "index_products_on_is_active"
    t.index ["is_featured"], name: "index_products_on_is_featured"
    t.index ["sku"], name: "index_products_on_sku", unique: true
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "stocks", force: :cascade do |t|
    t.integer "product_id", null: false
    t.string "sku", null: false
    t.string "color"
    t.string "size"
    t.string "material"
    t.integer "quantity", default: 0, null: false
    t.decimal "price_adjustment", precision: 10, scale: 2, default: "0.0"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["product_id", "color", "size", "material"], name: "index_variants_on_product_and_attributes", unique: true
    t.index ["product_id"], name: "index_stocks_on_product_id"
    t.index ["quantity"], name: "index_stocks_on_quantity"
    t.index ["sku"], name: "index_stocks_on_sku", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "first_name"
    t.string "last_name"
    t.integer "role"
    t.datetime "last_seen_at"
    t.string "preferred_locale", default: "en", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.index ["last_seen_at"], name: "index_users_on_last_seen_at"
    t.index ["preferred_locale"], name: "index_users_on_preferred_locale"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "cart_items", "carts"
  add_foreign_key "cart_items", "products"
  add_foreign_key "carts", "users"
  add_foreign_key "custom_product_requests", "users"
  add_foreign_key "order_items", "orders"
  add_foreign_key "order_items", "products"
  add_foreign_key "orders", "users"
  add_foreign_key "products", "categories"
  add_foreign_key "products", "custom_product_requests"
  add_foreign_key "sessions", "users"
  add_foreign_key "stocks", "products"
end
