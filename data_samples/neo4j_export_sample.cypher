// ==============================================
// Nuclear Safety Criteria Knowledge Graph (SAMPLE — illustrates shape only)
// ==============================================

CREATE CONSTRAINT IF NOT EXISTS FOR (n:Criterion) REQUIRE n.id IS UNIQUE;
CREATE INDEX criterion_regulation_idx IF NOT EXISTS FOR (n:Criterion) ON (n.regulation);

// Example nodes for category: Example Category Name
CREATE (:Criterion {id: "USNRC_Example_Criterion", label: "Example Criterion", regulation: "USNRC", category: "Example Category Name"});
CREATE (:Criterion {id: "CNSC_Example_Requirement", label: "Example Requirement", regulation: "CNSC", category: "Example Category Name"});

// Example relationship
MATCH (a:Criterion {id: "USNRC_Example_Criterion"}), (b:Criterion {id: "CNSC_Example_Requirement"})
CREATE (a)-[:STRICTER_THAN {confidence: 0.9}]->(b);
