import type { Express } from "express";
import { createServer, type Server } from "http";
import { storage } from "./storage";
import { insertMetricReadingSchema, insertAlertSchema, insertSiteSchema, insertAlertThresholdSchema } from "@shared/schema";
import { z } from "zod";

export async function registerRoutes(app: Express): Promise<Server> {
  // Get user's sites
  app.get("/api/sites", async (req, res) => {
    try {
      const userId = req.query.userId as string;
      if (!userId) {
        return res.status(400).json({ error: "userId is required" });
      }
      const sites = await storage.getSites(userId);
      res.json(sites);
    } catch (error) {
      console.error("Error fetching sites:", error);
      res.status(500).json({ error: "Failed to fetch sites" });
    }
  });

  // Create a new site
  app.post("/api/sites", async (req, res) => {
    try {
      const siteData = insertSiteSchema.parse(req.body);
      const site = await storage.createSite(siteData);
      res.json(site);
    } catch (error) {
      console.error("Error creating site:", error);
      res.status(400).json({ error: "Failed to create site" });
    }
  });

  // Get readings for a site
  app.get("/api/readings", async (req, res) => {
    try {
      const siteId = req.query.siteId as string;
      const limit = req.query.limit ? parseInt(req.query.limit as string) : 100;
      
      if (!siteId) {
        return res.status(400).json({ error: "siteId is required" });
      }
      
      const readings = await storage.getReadings(siteId, limit);
      res.json(readings);
    } catch (error) {
      console.error("Error fetching readings:", error);
      res.status(500).json({ error: "Failed to fetch readings" });
    }
  });

  // Get latest readings for a site
  app.get("/api/readings/latest", async (req, res) => {
    try {
      const siteId = req.query.siteId as string;
      
      if (!siteId) {
        return res.status(400).json({ error: "siteId is required" });
      }
      
      const readings = await storage.getLatestReadings(siteId);
      res.json(readings);
    } catch (error) {
      console.error("Error fetching latest readings:", error);
      res.status(500).json({ error: "Failed to fetch latest readings" });
    }
  });

  // Create a new reading
  app.post("/api/readings", async (req, res) => {
    try {
      const readingData = insertMetricReadingSchema.parse(req.body);
      const reading = await storage.createReading(readingData);
      
      // Check thresholds and create alerts if needed
      const thresholds = await storage.getThresholds(reading.siteId);
      for (const threshold of thresholds) {
        if (threshold.metricType === reading.metricType) {
          const value = parseFloat(reading.value);
          let exceeded = null;
          
          if (threshold.minValue && value < parseFloat(threshold.minValue)) {
            exceeded = "min";
          } else if (threshold.maxValue && value > parseFloat(threshold.maxValue)) {
            exceeded = "max";
          }
          
          if (exceeded) {
            await storage.createAlert({
              thresholdId: threshold.id,
              metricReadingId: reading.id,
              siteId: reading.siteId,
              alertType: reading.metricType,
              severity: threshold.severity,
              title: `${reading.metricType} ${exceeded === "min" ? "Low" : "High"}`,
              message: `${reading.metricType} is ${exceeded === "min" ? "below" : "above"} threshold`,
              metricValue: reading.value,
              thresholdExceeded: exceeded,
              status: "active",
            });
          }
        }
      }
      
      res.json(reading);
    } catch (error) {
      console.error("Error creating reading:", error);
      res.status(400).json({ error: "Failed to create reading" });
    }
  });

  // Get alerts for a site
  app.get("/api/alerts", async (req, res) => {
    try {
      const siteId = req.query.siteId as string;
      const status = req.query.status as string | undefined;
      
      if (!siteId) {
        return res.status(400).json({ error: "siteId is required" });
      }
      
      const alerts = await storage.getAlerts(siteId, status);
      res.json(alerts);
    } catch (error) {
      console.error("Error fetching alerts:", error);
      res.status(500).json({ error: "Failed to fetch alerts" });
    }
  });

  // Update alert status
  app.patch("/api/alerts/:id", async (req, res) => {
    try {
      const { id } = req.params;
      const updateData = z.object({
        status: z.string().optional(),
        acknowledgedBy: z.string().optional(),
        acknowledgedAt: z.date().optional(),
      }).parse(req.body);
      
      const alert = await storage.updateAlert(id, updateData);
      res.json(alert);
    } catch (error) {
      console.error("Error updating alert:", error);
      res.status(400).json({ error: "Failed to update alert" });
    }
  });

  // Get thresholds for a site
  app.get("/api/thresholds", async (req, res) => {
    try {
      const siteId = req.query.siteId as string;
      
      if (!siteId) {
        return res.status(400).json({ error: "siteId is required" });
      }
      
      const thresholds = await storage.getThresholds(siteId);
      res.json(thresholds);
    } catch (error) {
      console.error("Error fetching thresholds:", error);
      res.status(500).json({ error: "Failed to fetch thresholds" });
    }
  });

  // Create a threshold
  app.post("/api/thresholds", async (req, res) => {
    try {
      const thresholdData = insertAlertThresholdSchema.parse(req.body);
      const threshold = await storage.createThreshold(thresholdData);
      res.json(threshold);
    } catch (error) {
      console.error("Error creating threshold:", error);
      res.status(400).json({ error: "Failed to create threshold" });
    }
  });

  // Get user settings
  app.get("/api/settings", async (req, res) => {
    try {
      const userId = req.query.userId as string;
      
      if (!userId) {
        return res.status(400).json({ error: "userId is required" });
      }
      
      const settings = await storage.getUserSettings(userId);
      res.json(settings || {});
    } catch (error) {
      console.error("Error fetching settings:", error);
      res.status(500).json({ error: "Failed to fetch settings" });
    }
  });

  // Update user settings
  app.patch("/api/settings", async (req, res) => {
    try {
      const { userId, ...settings } = req.body;
      
      if (!userId) {
        return res.status(400).json({ error: "userId is required" });
      }
      
      const updated = await storage.updateUserSettings(userId, settings);
      res.json(updated);
    } catch (error) {
      console.error("Error updating settings:", error);
      res.status(400).json({ error: "Failed to update settings" });
    }
  });

  const httpServer = createServer(app);
  return httpServer;
}
