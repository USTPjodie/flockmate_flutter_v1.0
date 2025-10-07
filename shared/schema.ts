import { sql } from "drizzle-orm";
import { pgTable, text, varchar, decimal, timestamp, boolean, uuid, integer, date } from "drizzle-orm/pg-core";
import { createInsertSchema } from "drizzle-zod";
import { z } from "zod";

// User profiles (extends Supabase auth)
export const profiles = pgTable("profiles", {
  id: uuid("id").primaryKey(),
  email: text("email").notNull(),
  fullName: text("full_name"),
  role: text("role").notNull().default("farmer"), // 'technician' or 'farmer'
  phoneNumber: text("phone_number"),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
});

export const insertProfileSchema = createInsertSchema(profiles).omit({
  id: true,
  createdAt: true,
  updatedAt: true,
});

export type InsertProfile = z.infer<typeof insertProfileSchema>;
export type Profile = typeof profiles.$inferSelect;

// Poultry Cycles
export const cycles = pgTable("cycles", {
  id: uuid("id").primaryKey().default(sql`gen_random_uuid()`),
  cycleNumber: text("cycle_number").notNull(),
  farmerId: uuid("farmer_id").notNull(),
  technicianId: uuid("technician_id"),
  status: text("status").notNull().default("planned"), // 'planned', 'active', 'harvested', 'completed', 'closed'
  startDate: date("start_date"),
  endDate: date("end_date"),
  targetBirds: integer("target_birds"),
  houseNumber: text("house_number"),
  notes: text("notes"),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
});

export const insertCycleSchema = createInsertSchema(cycles).omit({
  id: true,
  createdAt: true,
  updatedAt: true,
});

export type InsertCycle = z.infer<typeof insertCycleSchema>;
export type Cycle = typeof cycles.$inferSelect;

// DOC (Day Old Chicks) Loading
export const docLoadings = pgTable("doc_loadings", {
  id: uuid("id").primaryKey().default(sql`gen_random_uuid()`),
  cycleId: uuid("cycle_id").notNull(),
  loadingDate: date("loading_date").notNull(),
  numberOfChicks: integer("number_of_chicks").notNull(),
  supplier: text("supplier"),
  batchNumber: text("batch_number"),
  loadedBy: uuid("loaded_by").notNull(),
  notes: text("notes"),
  createdAt: timestamp("created_at").defaultNow().notNull(),
});

export const insertDocLoadingSchema = createInsertSchema(docLoadings).omit({
  id: true,
  createdAt: true,
});

export type InsertDocLoading = z.infer<typeof insertDocLoadingSchema>;
export type DocLoading = typeof docLoadings.$inferSelect;

// Supply Deliveries
export const supplyDeliveries = pgTable("supply_deliveries", {
  id: uuid("id").primaryKey().default(sql`gen_random_uuid()`),
  cycleId: uuid("cycle_id").notNull(),
  deliveryDate: date("delivery_date").notNull(),
  supplyType: text("supply_type").notNull(), // 'feed', 'medicine', 'vaccine', 'equipment'
  quantity: decimal("quantity", { precision: 10, scale: 2 }).notNull(),
  unit: text("unit").notNull(),
  supplier: text("supplier"),
  cost: decimal("cost", { precision: 10, scale: 2 }),
  deliveredBy: uuid("delivered_by").notNull(),
  status: text("status").notNull().default("submitted"), // 'submitted', 'approved', 'rejected', 'resubmitted'
  notes: text("notes"),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
});

export const insertSupplyDeliverySchema = createInsertSchema(supplyDeliveries).omit({
  id: true,
  createdAt: true,
  updatedAt: true,
});

export type InsertSupplyDelivery = z.infer<typeof insertSupplyDeliverySchema>;
export type SupplyDelivery = typeof supplyDeliveries.$inferSelect;

// Grower Monitoring (daily records)
export const growerRecords = pgTable("grower_records", {
  id: uuid("id").primaryKey().default(sql`gen_random_uuid()`),
  cycleId: uuid("cycle_id").notNull(),
  recordDate: date("record_date").notNull(),
  age: integer("age").notNull(), // days old
  mortality: integer("mortality").default(0),
  feedConsumption: decimal("feed_consumption", { precision: 10, scale: 2 }),
  waterConsumption: decimal("water_consumption", { precision: 10, scale: 2 }),
  avgWeight: decimal("avg_weight", { precision: 10, scale: 2 }),
  temperature: decimal("temperature", { precision: 5, scale: 2 }),
  humidity: decimal("humidity", { precision: 5, scale: 2 }),
  recordedBy: uuid("recorded_by").notNull(),
  notes: text("notes"),
  createdAt: timestamp("created_at").defaultNow().notNull(),
});

export const insertGrowerRecordSchema = createInsertSchema(growerRecords).omit({
  id: true,
  createdAt: true,
});

export type InsertGrowerRecord = z.infer<typeof insertGrowerRecordSchema>;
export type GrowerRecord = typeof growerRecords.$inferSelect;

// Harvests
export const harvests = pgTable("harvests", {
  id: uuid("id").primaryKey().default(sql`gen_random_uuid()`),
  cycleId: uuid("cycle_id").notNull(),
  harvestDate: date("harvest_date").notNull(),
  totalBirdsHarvested: integer("total_birds_harvested").notNull(),
  totalWeight: decimal("total_weight", { precision: 10, scale: 2 }).notNull(),
  avgWeight: decimal("avg_weight", { precision: 10, scale: 2 }).notNull(),
  buyer: text("buyer"),
  pricePerKg: decimal("price_per_kg", { precision: 10, scale: 2 }),
  totalRevenue: decimal("total_revenue", { precision: 12, scale: 2 }),
  harvestedBy: uuid("harvested_by").notNull(),
  status: text("status").notNull().default("submitted"), // 'submitted', 'approved', 'rejected', 'resubmitted'
  notes: text("notes"),
  createdAt: timestamp("created_at").defaultNow().notNull(),
  updatedAt: timestamp("updated_at").defaultNow().notNull(),
});

export const insertHarvestSchema = createInsertSchema(harvests).omit({
  id: true,
  createdAt: true,
  updatedAt: true,
});

export type InsertHarvest = z.infer<typeof insertHarvestSchema>;
export type Harvest = typeof harvests.$inferSelect;

// Performance Reconciliation (post-harvest analysis)
export const reconciliations = pgTable("reconciliations", {
  id: uuid("id").primaryKey().default(sql`gen_random_uuid()`),
  cycleId: uuid("cycle_id").notNull(),
  totalMortality: integer("total_mortality").notNull(),
  survivalRate: decimal("survival_rate", { precision: 5, scale: 2 }),
  fcr: decimal("fcr", { precision: 5, scale: 2 }), // Feed Conversion Ratio
  totalFeedUsed: decimal("total_feed_used", { precision: 10, scale: 2 }),
  totalCost: decimal("total_cost", { precision: 12, scale: 2 }),
  totalRevenue: decimal("total_revenue", { precision: 12, scale: 2 }),
  profit: decimal("profit", { precision: 12, scale: 2 }),
  performanceIndex: decimal("performance_index", { precision: 5, scale: 2 }),
  reconciledBy: uuid("reconciled_by").notNull(),
  notes: text("notes"),
  createdAt: timestamp("created_at").defaultNow().notNull(),
});

export const insertReconciliationSchema = createInsertSchema(reconciliations).omit({
  id: true,
  createdAt: true,
});

export type InsertReconciliation = z.infer<typeof insertReconciliationSchema>;
export type Reconciliation = typeof reconciliations.$inferSelect;
