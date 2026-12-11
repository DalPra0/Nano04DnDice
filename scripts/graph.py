"""Reconstrói graphify-out/. Uso: uv tool run --from graphifyy python scripts/graph.py

Existe porque o graphify cria um nó por `import` do Swift e o pendura num arquivo
qualquer, inventando acoplamento. `graphify update` direto traz esses nós de volta.
"""
import subprocess
from pathlib import Path

from graphify.analyze import god_nodes, suggest_questions, surprising_connections
from graphify.build import build_from_json
from graphify.cluster import cluster, score_all
from graphify.detect import detect, save_manifest
from graphify.export import to_json
from graphify.extract import extract
from graphify.report import generate

root = Path(__file__).resolve().parent.parent
out = root / "graphify-out"
out.mkdir(exist_ok=True)

found = detect(root)
data = extract([Path(f) for f in found["files"]["code"]], cache_root=root, root=root)
modules = {n["id"] for n in data["nodes"] if n.get("type") == "module"}
assert modules, "graphify mudou o formato dos imports: revise este filtro"
data["nodes"] = [n for n in data["nodes"] if n["id"] not in modules]
data["edges"] = [e for e in data["edges"] if e["source"] not in modules and e["target"] not in modules]

graph = build_from_json(data, root=str(root))
communities = cluster(graph)
labels = {c: graph.nodes[max(ids, key=graph.degree)]["label"] for c, ids in communities.items()}
assert to_json(graph, communities, str(out / "graph.json"), force=True, community_labels=labels)
report = generate(graph, communities, score_all(graph, communities), labels, god_nodes(graph),
                  surprising_connections(graph, communities), found, {"input": 0, "output": 0}, str(root),
                  suggested_questions=suggest_questions(graph, communities, labels))
(out / "GRAPH_REPORT.md").write_text(report, encoding="utf-8")
(out / ".graphify_labels.json").write_text(__import__("json").dumps({str(k): v for k, v in labels.items()}), encoding="utf-8")
save_manifest(found["files"], root=str(root))
subprocess.run(["graphify", "export", "html"], cwd=root, check=True)
print(f"{len(found['files']['code'])} arquivos, {graph.number_of_nodes()} nós, "
      f"{graph.number_of_edges()} arestas, {len(communities)} grupos, {len(modules)} imports de framework removidos")
