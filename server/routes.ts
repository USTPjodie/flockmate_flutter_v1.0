import type { Express } from "express";
import { createServer, type Server } from "http";
import { storage } from "./storage";
import {
  insertCycleSchema,
  insertDocLoadingSchema,
  insertSupplyDeliverySchema,
  insertGrowerRecordSchema,
  insertHarvestSchema,
  insertReconciliationSchema,
} from "@shared/schema";

export async function registerRoutes(app: Express): Promise<Server> {
  // Cycles
  app.get("/api/cycles", async (req, res) => {
    try {
      const { userId, role } = req.query;
      if (!userId || !role) {
        return res.status(400).json({ error: "userId and role are required" });
      }
      const cycles = await storage.getCycles(userId as string, role as string);
      res.json(cycles);
    } catch (error) {
      console.error("Error fetching cycles:", error);
      res.status(500).json({ error: "Failed to fetch cycles" });
    }
  });

  app.get("/api/cycles/:id", async (req, res) => {
    try {
      const cycle = await storage.getCycle(req.params.id);
      res.json(cycle);
    } catch (error) {
      console.error("Error fetching cycle:", error);
      res.status(500).json({ error: "Failed to fetch cycle" });
    }
  });

  app.post("/api/cycles", async (req, res) => {
    try {
      const cycleData = insertCycleSchema.parse(req.body);
      
      // Validate that at least one of farmerId or technicianId is provided
      if (!cycleData.farmerId && !cycleData.technicianId) {
        return res.status(400).json({ 
          error: "Either farmerId or technicianId must be provided" 
        });
      }
      
      const cycle = await storage.createCycle(cycleData);
      res.json(cycle);
    } catch (error) {
      console.error("Error creating cycle:", error);
      res.status(400).json({ error: "Failed to create cycle" });
    }
  });

  app.patch("/api/cycles/:id", async (req, res) => {
    try {
      const cycle = await storage.updateCycle(req.params.id, req.body);
      res.json(cycle);
    } catch (error) {
      console.error("Error updating cycle:", error);
      res.status(400).json({ error: "Failed to update cycle" });
    }
  });

  // DOC Loadings
  app.get("/api/doc-loadings", async (req, res) => {
    try {
      const { cycleId } = req.query;
      if (!cycleId) {
        return res.status(400).json({ error: "cycleId is required" });
      }
      const loadings = await storage.getDocLoadings(cycleId as string);
      res.json(loadings);
    } catch (error) {
      console.error("Error fetching DOC loadings:", error);
      res.status(500).json({ error: "Failed to fetch DOC loadings" });
    }
  });

  app.post("/api/doc-loadings", async (req, res) => {
    try {
      const loadingData = insertDocLoadingSchema.parse(req.body);
      const loading = await storage.createDocLoading(loadingData);
      res.json(loading);
    } catch (error) {
      console.error("Error creating DOC loading:", error);
      res.status(400).json({ error: "Failed to create DOC loading" });
    }
  });

  // Supply Deliveries
  app.get("/api/supply-deliveries", async (req, res) => {
    try {
      const { cycleId } = req.query;
      if (!cycleId) {
        return res.status(400).json({ error: "cycleId is required" });
      }
      const deliveries = await storage.getSupplyDeliveries(cycleId as string);
      res.json(deliveries);
    } catch (error) {
      console.error("Error fetching supply deliveries:", error);
      res.status(500).json({ error: "Failed to fetch supply deliveries" });
    }
  });

  app.post("/api/supply-deliveries", async (req, res) => {
    try {
      const deliveryData = insertSupplyDeliverySchema.parse(req.body);
      const delivery = await storage.createSupplyDelivery(deliveryData);
      res.json(delivery);
    } catch (error) {
      console.error("Error creating supply delivery:", error);
      res.status(400).json({ error: "Failed to create supply delivery" });
    }
  });

  app.patch("/api/supply-deliveries/:id", async (req, res) => {
    try {
      const delivery = await storage.updateSupplyDelivery(req.params.id, req.body);
      res.json(delivery);
    } catch (error) {
      console.error("Error updating supply delivery:", error);
      res.status(400).json({ error: "Failed to update supply delivery" });
    }
  });

  // Grower Records
  app.get("/api/grower-records", async (req, res) => {
    try {
      const { cycleId } = req.query;
      if (!cycleId) {
        return res.status(400).json({ error: "cycleId is required" });
      }
      const records = await storage.getGrowerRecords(cycleId as string);
      res.json(records);
    } catch (error) {
      console.error("Error fetching grower records:", error);
      res.status(500).json({ error: "Failed to fetch grower records" });
    }
  });

  app.get("/api/grower-records/latest", async (req, res) => {
    try {
      const { cycleId } = req.query;
      if (!cycleId) {
        return res.status(400).json({ error: "cycleId is required" });
      }
      const record = await storage.getLatestGrowerRecord(cycleId as string);
      res.json(record);
    } catch (error) {
      console.error("Error fetching latest grower record:", error);
      res.status(500).json({ error: "Failed to fetch latest grower record" });
    }
  });

  app.post("/api/grower-records", async (req, res) => {
    try {
      const recordData = insertGrowerRecordSchema.parse(req.body);
      const record = await storage.createGrowerRecord(recordData);
      res.json(record);
    } catch (error) {
      console.error("Error creating grower record:", error);
      res.status(400).json({ error: "Failed to create grower record" });
    }
  });

  // Harvests
  app.get("/api/harvests", async (req, res) => {
    try {
      const { cycleId } = req.query;
      if (!cycleId) {
        return res.status(400).json({ error: "cycleId is required" });
      }
      const harvests = await storage.getHarvests(cycleId as string);
      res.json(harvests);
    } catch (error) {
      console.error("Error fetching harvests:", error);
      res.status(500).json({ error: "Failed to fetch harvests" });
    }
  });

  app.post("/api/harvests", async (req, res) => {
    try {
      const harvestData = insertHarvestSchema.parse(req.body);
      const harvest = await storage.createHarvest(harvestData);
      res.json(harvest);
    } catch (error) {
      console.error("Error creating harvest:", error);
      res.status(400).json({ error: "Failed to create harvest" });
    }
  });

  app.patch("/api/harvests/:id", async (req, res) => {
    try {
      const harvest = await storage.updateHarvest(req.params.id, req.body);
      res.json(harvest);
    } catch (error) {
      console.error("Error updating harvest:", error);
      res.status(400).json({ error: "Failed to update harvest" });
    }
  });

  // Reconciliation
  app.get("/api/reconciliations", async (req, res) => {
    try {
      const { cycleId } = req.query;
      if (!cycleId) {
        return res.status(400).json({ error: "cycleId is required" });
      }
      const reconciliation = await storage.getReconciliation(cycleId as string);
      res.json(reconciliation);
    } catch (error) {
      console.error("Error fetching reconciliation:", error);
      res.status(500).json({ error: "Failed to fetch reconciliation" });
    }
  });

  app.post("/api/reconciliations", async (req, res) => {
    try {
      const reconciliationData = insertReconciliationSchema.parse(req.body);
      const reconciliation = await storage.createReconciliation(reconciliationData);
      res.json(reconciliation);
    } catch (error) {
      console.error("Error creating reconciliation:", error);
      res.status(400).json({ error: "Failed to create reconciliation" });
    }
  });

  const httpServer = createServer(app);
  return httpServer;
}
