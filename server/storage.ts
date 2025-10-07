import { eq, desc, and } from "drizzle-orm";
import { drizzle } from "drizzle-orm/neon-serverless";
import { Pool, neonConfig } from "@neondatabase/serverless";
import ws from "ws";
import * as schema from "@shared/schema";
import type {
  Profile,
  InsertProfile,
  Cycle,
  InsertCycle,
  DocLoading,
  InsertDocLoading,
  SupplyDelivery,
  InsertSupplyDelivery,
  GrowerRecord,
  InsertGrowerRecord,
  Harvest,
  InsertHarvest,
  Reconciliation,
  InsertReconciliation,
} from "@shared/schema";

neonConfig.webSocketConstructor = ws;

const pool = new Pool({ connectionString: process.env.DATABASE_URL });
const db = drizzle(pool, { schema });

export interface IStorage {
  // Profile methods
  getProfile(id: string): Promise<Profile | undefined>;
  createProfile(profile: InsertProfile): Promise<Profile>;
  updateProfile(id: string, profile: Partial<InsertProfile>): Promise<Profile | undefined>;

  // Cycle methods
  getCycles(userId: string, role: string): Promise<Cycle[]>;
  getCycle(id: string): Promise<Cycle | undefined>;
  createCycle(cycle: InsertCycle): Promise<Cycle>;
  updateCycle(id: string, update: Partial<InsertCycle>): Promise<Cycle | undefined>;

  // DOC Loading methods
  getDocLoadings(cycleId: string): Promise<DocLoading[]>;
  createDocLoading(loading: InsertDocLoading): Promise<DocLoading>;

  // Supply Delivery methods
  getSupplyDeliveries(cycleId: string): Promise<SupplyDelivery[]>;
  createSupplyDelivery(delivery: InsertSupplyDelivery): Promise<SupplyDelivery>;
  updateSupplyDelivery(id: string, update: Partial<InsertSupplyDelivery>): Promise<SupplyDelivery | undefined>;

  // Grower Record methods
  getGrowerRecords(cycleId: string): Promise<GrowerRecord[]>;
  getLatestGrowerRecord(cycleId: string): Promise<GrowerRecord | undefined>;
  createGrowerRecord(record: InsertGrowerRecord): Promise<GrowerRecord>;

  // Harvest methods
  getHarvests(cycleId: string): Promise<Harvest[]>;
  createHarvest(harvest: InsertHarvest): Promise<Harvest>;
  updateHarvest(id: string, update: Partial<InsertHarvest>): Promise<Harvest | undefined>;

  // Reconciliation methods
  getReconciliation(cycleId: string): Promise<Reconciliation | undefined>;
  createReconciliation(reconciliation: InsertReconciliation): Promise<Reconciliation>;
}

export class DbStorage implements IStorage {
  async getProfile(id: string): Promise<Profile | undefined> {
    const result = await db.select().from(schema.profiles).where(eq(schema.profiles.id, id)).limit(1);
    return result[0];
  }

  async createProfile(profile: InsertProfile): Promise<Profile> {
    const result = await db.insert(schema.profiles).values(profile).returning();
    return result[0];
  }

  async updateProfile(id: string, profile: Partial<InsertProfile>): Promise<Profile | undefined> {
    const result = await db.update(schema.profiles)
      .set({ ...profile, updatedAt: new Date() })
      .where(eq(schema.profiles.id, id))
      .returning();
    return result[0];
  }

  async getCycles(userId: string, role: string): Promise<Cycle[]> {
    if (role === "technician") {
      return db.select().from(schema.cycles)
        .where(eq(schema.cycles.technicianId, userId))
        .orderBy(desc(schema.cycles.createdAt));
    } else {
      return db.select().from(schema.cycles)
        .where(eq(schema.cycles.farmerId, userId))
        .orderBy(desc(schema.cycles.createdAt));
    }
  }

  async getCycle(id: string): Promise<Cycle | undefined> {
    const result = await db.select().from(schema.cycles).where(eq(schema.cycles.id, id)).limit(1);
    return result[0];
  }

  async createCycle(cycle: InsertCycle): Promise<Cycle> {
    const result = await db.insert(schema.cycles).values(cycle).returning();
    return result[0];
  }

  async updateCycle(id: string, update: Partial<InsertCycle>): Promise<Cycle | undefined> {
    const result = await db.update(schema.cycles)
      .set({ ...update, updatedAt: new Date() })
      .where(eq(schema.cycles.id, id))
      .returning();
    return result[0];
  }

  async getDocLoadings(cycleId: string): Promise<DocLoading[]> {
    return db.select().from(schema.docLoadings)
      .where(eq(schema.docLoadings.cycleId, cycleId))
      .orderBy(desc(schema.docLoadings.loadingDate));
  }

  async createDocLoading(loading: InsertDocLoading): Promise<DocLoading> {
    const result = await db.insert(schema.docLoadings).values(loading).returning();
    return result[0];
  }

  async getSupplyDeliveries(cycleId: string): Promise<SupplyDelivery[]> {
    return db.select().from(schema.supplyDeliveries)
      .where(eq(schema.supplyDeliveries.cycleId, cycleId))
      .orderBy(desc(schema.supplyDeliveries.deliveryDate));
  }

  async createSupplyDelivery(delivery: InsertSupplyDelivery): Promise<SupplyDelivery> {
    const result = await db.insert(schema.supplyDeliveries).values(delivery).returning();
    return result[0];
  }

  async updateSupplyDelivery(id: string, update: Partial<InsertSupplyDelivery>): Promise<SupplyDelivery | undefined> {
    const result = await db.update(schema.supplyDeliveries)
      .set({ ...update, updatedAt: new Date() })
      .where(eq(schema.supplyDeliveries.id, id))
      .returning();
    return result[0];
  }

  async getGrowerRecords(cycleId: string): Promise<GrowerRecord[]> {
    return db.select().from(schema.growerRecords)
      .where(eq(schema.growerRecords.cycleId, cycleId))
      .orderBy(desc(schema.growerRecords.recordDate));
  }

  async getLatestGrowerRecord(cycleId: string): Promise<GrowerRecord | undefined> {
    const result = await db.select().from(schema.growerRecords)
      .where(eq(schema.growerRecords.cycleId, cycleId))
      .orderBy(desc(schema.growerRecords.recordDate))
      .limit(1);
    return result[0];
  }

  async createGrowerRecord(record: InsertGrowerRecord): Promise<GrowerRecord> {
    const result = await db.insert(schema.growerRecords).values(record).returning();
    return result[0];
  }

  async getHarvests(cycleId: string): Promise<Harvest[]> {
    return db.select().from(schema.harvests)
      .where(eq(schema.harvests.cycleId, cycleId))
      .orderBy(desc(schema.harvests.harvestDate));
  }

  async createHarvest(harvest: InsertHarvest): Promise<Harvest> {
    const result = await db.insert(schema.harvests).values(harvest).returning();
    return result[0];
  }

  async updateHarvest(id: string, update: Partial<InsertHarvest>): Promise<Harvest | undefined> {
    const result = await db.update(schema.harvests)
      .set({ ...update, updatedAt: new Date() })
      .where(eq(schema.harvests.id, id))
      .returning();
    return result[0];
  }

  async getReconciliation(cycleId: string): Promise<Reconciliation | undefined> {
    const result = await db.select().from(schema.reconciliations)
      .where(eq(schema.reconciliations.cycleId, cycleId))
      .limit(1);
    return result[0];
  }

  async createReconciliation(reconciliation: InsertReconciliation): Promise<Reconciliation> {
    const result = await db.insert(schema.reconciliations).values(reconciliation).returning();
    return result[0];
  }
}

export const storage = new DbStorage();
