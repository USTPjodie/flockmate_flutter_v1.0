CREATE TABLE "cycles" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"cycle_number" text NOT NULL,
	"farmer_id" uuid NOT NULL,
	"technician_id" uuid,
	"status" text DEFAULT 'planned' NOT NULL,
	"start_date" date,
	"end_date" date,
	"target_birds" integer,
	"house_number" text,
	"notes" text,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "doc_loadings" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"cycle_id" uuid NOT NULL,
	"loading_date" date NOT NULL,
	"number_of_chicks" integer NOT NULL,
	"supplier" text,
	"batch_number" text,
	"loaded_by" uuid NOT NULL,
	"notes" text,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "grower_records" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"cycle_id" uuid NOT NULL,
	"record_date" date NOT NULL,
	"age" integer NOT NULL,
	"mortality" integer DEFAULT 0,
	"feed_consumption" numeric(10, 2),
	"water_consumption" numeric(10, 2),
	"avg_weight" numeric(10, 2),
	"temperature" numeric(5, 2),
	"humidity" numeric(5, 2),
	"recorded_by" uuid NOT NULL,
	"notes" text,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "harvests" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"cycle_id" uuid NOT NULL,
	"harvest_date" date NOT NULL,
	"total_birds_harvested" integer NOT NULL,
	"total_weight" numeric(10, 2) NOT NULL,
	"avg_weight" numeric(10, 2) NOT NULL,
	"buyer" text,
	"price_per_kg" numeric(10, 2),
	"total_revenue" numeric(12, 2),
	"harvested_by" uuid NOT NULL,
	"status" text DEFAULT 'submitted' NOT NULL,
	"notes" text,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "profiles" (
	"id" uuid PRIMARY KEY NOT NULL,
	"email" text NOT NULL,
	"full_name" text,
	"role" text DEFAULT 'farmer' NOT NULL,
	"phone_number" text,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "reconciliations" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"cycle_id" uuid NOT NULL,
	"total_mortality" integer NOT NULL,
	"survival_rate" numeric(5, 2),
	"fcr" numeric(5, 2),
	"total_feed_used" numeric(10, 2),
	"total_cost" numeric(12, 2),
	"total_revenue" numeric(12, 2),
	"profit" numeric(12, 2),
	"performance_index" numeric(5, 2),
	"reconciled_by" uuid NOT NULL,
	"notes" text,
	"created_at" timestamp DEFAULT now() NOT NULL
);
--> statement-breakpoint
CREATE TABLE "supply_deliveries" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"cycle_id" uuid NOT NULL,
	"delivery_date" date NOT NULL,
	"supply_type" text NOT NULL,
	"quantity" numeric(10, 2) NOT NULL,
	"unit" text NOT NULL,
	"supplier" text,
	"cost" numeric(10, 2),
	"delivered_by" uuid NOT NULL,
	"status" text DEFAULT 'submitted' NOT NULL,
	"notes" text,
	"created_at" timestamp DEFAULT now() NOT NULL,
	"updated_at" timestamp DEFAULT now() NOT NULL
);
