import { eq, desc, and } from "drizzle-orm";
import { drizzle } from "drizzle-orm/neon-serverless";
import { Pool, neonConfig } from "@neondatabase/serverless";
import ws from "ws";
import * as schema from "@shared/schema";
import type {
  Profile,
  InsertProfile,
  Site,
  InsertSite,
  MetricReading,
  InsertMetricReading,
  Alert,
  InsertAlert,
  AlertThreshold,
  InsertAlertThreshold,
  UserSettings,
  InsertUserSettings,
} from "@shared/schema";

neonConfig.webSocketConstructor = ws;

const pool = new Pool({ connectionString: process.env.DATABASE_URL });
const db = drizzle(pool, { schema });

export interface IStorage {
  // Profile methods
  getProfile(id: string): Promise<Profile | undefined>;
  createProfile(profile: InsertProfile): Promise<Profile>;
  updateProfile(id: string, profile: Partial<InsertProfile>): Promise<Profile | undefined>;

  // Site methods
  getSites(userId: string): Promise<Site[]>;
  getSite(id: string): Promise<Site | undefined>;
  createSite(site: InsertSite): Promise<Site>;

  // Metric reading methods
  getReadings(siteId: string, limit?: number): Promise<MetricReading[]>;
  getLatestReadings(siteId: string): Promise<MetricReading[]>;
  createReading(reading: InsertMetricReading): Promise<MetricReading>;
  
  // Alert methods
  getAlerts(siteId: string, status?: string): Promise<Alert[]>;
  createAlert(alert: InsertAlert): Promise<Alert>;
  updateAlert(id: string, update: Partial<InsertAlert>): Promise<Alert | undefined>;
  
  // Alert threshold methods
  getThresholds(siteId: string): Promise<AlertThreshold[]>;
  createThreshold(threshold: InsertAlertThreshold): Promise<AlertThreshold>;
  
  // User settings methods
  getUserSettings(userId: string): Promise<UserSettings | undefined>;
  updateUserSettings(userId: string, settings: Partial<InsertUserSettings>): Promise<UserSettings>;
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

  async getSites(userId: string): Promise<Site[]> {
    return db.select().from(schema.sites).where(eq(schema.sites.ownerId, userId));
  }

  async getSite(id: string): Promise<Site | undefined> {
    const result = await db.select().from(schema.sites).where(eq(schema.sites.id, id)).limit(1);
    return result[0];
  }

  async createSite(site: InsertSite): Promise<Site> {
    const result = await db.insert(schema.sites).values(site).returning();
    return result[0];
  }

  async getReadings(siteId: string, limit = 100): Promise<MetricReading[]> {
    return db.select()
      .from(schema.metricReadings)
      .where(eq(schema.metricReadings.siteId, siteId))
      .orderBy(desc(schema.metricReadings.readingTime))
      .limit(limit);
  }

  async getLatestReadings(siteId: string): Promise<MetricReading[]> {
    // Get the latest reading for each metric type
    return db.select()
      .from(schema.metricReadings)
      .where(eq(schema.metricReadings.siteId, siteId))
      .orderBy(desc(schema.metricReadings.readingTime))
      .limit(10);
  }

  async createReading(reading: InsertMetricReading): Promise<MetricReading> {
    const result = await db.insert(schema.metricReadings).values(reading).returning();
    return result[0];
  }

  async getAlerts(siteId: string, status?: string): Promise<Alert[]> {
    const conditions = [eq(schema.alerts.siteId, siteId)];
    if (status) {
      conditions.push(eq(schema.alerts.status, status));
    }
    return db.select()
      .from(schema.alerts)
      .where(and(...conditions))
      .orderBy(desc(schema.alerts.createdAt));
  }

  async createAlert(alert: InsertAlert): Promise<Alert> {
    const result = await db.insert(schema.alerts).values(alert).returning();
    return result[0];
  }

  async updateAlert(id: string, update: Partial<InsertAlert>): Promise<Alert | undefined> {
    const result = await db.update(schema.alerts)
      .set(update)
      .where(eq(schema.alerts.id, id))
      .returning();
    return result[0];
  }

  async getThresholds(siteId: string): Promise<AlertThreshold[]> {
    return db.select()
      .from(schema.alertThresholds)
      .where(eq(schema.alertThresholds.siteId, siteId));
  }

  async createThreshold(threshold: InsertAlertThreshold): Promise<AlertThreshold> {
    const result = await db.insert(schema.alertThresholds).values(threshold).returning();
    return result[0];
  }

  async getUserSettings(userId: string): Promise<UserSettings | undefined> {
    const result = await db.select()
      .from(schema.userSettings)
      .where(eq(schema.userSettings.userId, userId))
      .limit(1);
    return result[0];
  }

  async updateUserSettings(userId: string, settings: Partial<InsertUserSettings>): Promise<UserSettings> {
    const existing = await this.getUserSettings(userId);
    
    if (existing) {
      const result = await db.update(schema.userSettings)
        .set({ ...settings, updatedAt: new Date() })
        .where(eq(schema.userSettings.userId, userId))
        .returning();
      return result[0];
    } else {
      const result = await db.insert(schema.userSettings)
        .values({ userId, ...settings })
        .returning();
      return result[0];
    }
  }
}

export const storage = new DbStorage();
