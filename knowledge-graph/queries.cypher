// Nazwane zapytania do grafu reguł. ./ask.sh <name> uruchamia blok z jego `params` (JSON);
// ./ask.sh <name> '<json>' podmienia parametry. Wersje są liczbami całkowitymi: 0.21.0 to 2100.

// name: updater-rules-ce-0-21
// question: Which updater rules hold for ManimCE 0.21 and are not superseded?
// params: {"v": 2100, "concepts": ["add_updater", "remove_updater", "clear_updaters", "always_redraw", "suspend_updating", "resume_updating", "f_always"]}
MATCH (r:Rule)-[a:APPLIES_TO]->(:Flavor {name: 'ManimCE'})
WHERE (a.min_v IS NULL OR a.min_v <= $v) AND (a.max_v IS NULL OR a.max_v >= $v)
  AND EXISTS { (r)-[:MENTIONS]->(c:Concept) WHERE c.leaf IN $concepts }
  AND NOT EXISTS { (:Rule)-[:SUPERSEDES]->(r) }
  AND NOT EXISTS { (r)-[:SUPERSEDED_BY]->(:Concept) }
RETURN r.id AS id, r.statement AS statement
ORDER BY id;

// name: divergence-succession
// question: Every CE/GL divergence touching Succession.
// params: {"concept": "Succession"}
MATCH (r:Divergence)-[:MENTIONS]->(:Concept {leaf: $concept})
RETURN r.id AS id, r.statement AS statement
ORDER BY id;

// name: replaced-continualanimation
// question: What replaced ContinualAnimation?
// params: {"old": "ContinualAnimation"}
MATCH (r:Rule)-[:MENTIONS]->(:Concept {leaf: $old})
MATCH (r)-[:SUPERSEDED_BY]->(n:Concept)
RETURN n.name AS replacement, collect(r.id) AS by_rules
UNION
MATCH (:Concept {leaf: $old})-[:RENAMED_TO]->(n:Concept)
RETURN n.name AS replacement, [] AS by_rules;

// name: renamed-showcreation
// question: What is ShowCreation called in current ManimCE, and when did it change?
// params: {"old": "ShowCreation"}
MATCH p = (:Concept {leaf: $old})-[:RENAMED_TO*1..3]->(n:Concept)
WHERE NOT EXISTS { (n)-[:RENAMED_TO]->() }
OPTIONAL MATCH (r:Rule)-[:MENTIONS {in_title: true}]->(:Concept {leaf: $old})
RETURN [x IN nodes(p) | x.name] AS chain,
       collect(DISTINCT r.id) AS rules;

// name: contradictions-laggedstartmap
// question: Which rules about LaggedStartMap contradict each other, and which one won?
// params: {"concept": "LaggedStartMap"}
MATCH (a:Rule)-[k:CONTRADICTS]->(b:Rule)
WHERE EXISTS { (a)-[:MENTIONS]->(:Concept {leaf: $concept}) }
   OR EXISTS { (b)-[:MENTIONS]->(:Concept {leaf: $concept}) }
RETURN a.id AS a, b.id AS b, k.winner AS winner;

// name: duplicates-of-anim-051
// question: Which entries restate R-ANIM-051, so only one needs loading?
// params: {"id": "R-ANIM-051"}
MATCH (r:Rule {id: $id})
OPTIONAL MATCH (r)-[:DUPLICATES]-(d:Rule)
RETURN r.id AS id, r.statement AS statement, collect(d.id) AS duplicates;

// name: lag-ratio-by-flavor
// question: How does lag_ratio behave in ManimCE versus ManimGL?
// params: {"concept": "lag_ratio"}
MATCH (r:Rule)-[:MENTIONS]->(:Concept {leaf: $concept})
MATCH (r)-[:APPLIES_TO]->(f:Flavor)
WHERE f.name IN ['ManimCE', 'ManimGL']
RETURN f.name AS flavor, collect(r.id + ' ' + r.statement) AS rules
ORDER BY flavor;

// name: gl-only-time-span
// question: Porting a reference scene that uses time_span: which GL-only rules must be translated?
// params: {"concept": "time_span"}
MATCH (r:Rule)-[:APPLIES_TO]->(:Flavor {name: 'ManimGL'})
WHERE NOT EXISTS { (r)-[:APPLIES_TO]->(:Flavor {name: 'ManimCE'}) }
  AND EXISTS { (r)-[:MENTIONS {in_title: true}]->(:Concept {leaf: $concept}) }
RETURN r.id AS id, r.statement AS statement
ORDER BY id;

// name: valuetracker-neighbours-ce
// question: Which APIs come up alongside ValueTracker in ManimCE rules?
// params: {"concept": "ValueTracker"}
MATCH (r:Rule)-[:APPLIES_TO]->(:Flavor {name: 'ManimCE'})
WHERE EXISTS { (r)-[:MENTIONS]->(:Concept {leaf: $concept}) }
MATCH (r)-[:MENTIONS]->(c:Concept) WHERE c.leaf <> $concept
RETURN c.leaf AS concept, count(DISTINCT r) AS rules, collect(DISTINCT r.id) AS ids
ORDER BY rules DESC, concept
LIMIT 15;

// name: audited-animate-ce
// question: Which ManimCE rules about .animate were verified by the audit?
// params: {"concept": "animate"}
MATCH (r:Rule {verified: 'audit'})-[:APPLIES_TO]->(:Flavor {name: 'ManimCE'})
WHERE EXISTS { (r)-[:MENTIONS]->(:Concept {leaf: $concept}) }
RETURN r.id AS id, r.statement AS statement
ORDER BY id;

// name: rule
// question: Show one rule with its flavours, concepts and related rules.
// params: {"id": "R-EXT-007"}
MATCH (r:Rule {id: $id})
OPTIONAL MATCH (r)-[a:APPLIES_TO]->(f:Flavor)
OPTIONAL MATCH (r)-[:MENTIONS]->(c:Concept)
OPTIONAL MATCH (r)-[x:SUPERSEDES|DUPLICATES|CONTRADICTS]-(o:Rule)
RETURN r.id AS id, r.statement AS statement, r.kind AS kind, r.verified AS verified,
       collect(DISTINCT f.name) AS flavors, collect(DISTINCT c.name) AS concepts,
       collect(DISTINCT type(x) + ' ' + o.id) AS related;

// name: concept
// question: Every rule mentioning a concept, title mentions first.
// params: {"concept": "Transform"}
MATCH (r:Rule)-[m:MENTIONS]->(:Concept {leaf: $concept})
OPTIONAL MATCH (r)-[:APPLIES_TO]->(f:Flavor)
RETURN r.id AS id, m.in_title AS in_title, collect(DISTINCT f.name) AS flavors,
       r.statement AS statement
ORDER BY in_title DESC, id;
