import pandas as pd
import networkx as nx
import matplotlib.pyplot as plt

# === Étape 1 : Charger les dépendances depuis le fichier CSV ===
df = pd.read_csv('schema_graph/dependencies.csv')

# Supprimer les lignes sans dépendance
df = df.dropna(subset=['depends_on'])

# === Étape 2 : Créer un graphe orienté ===
G = nx.DiGraph()
for _, row in df.iterrows():
    G.add_edge(row['depends_on'].strip(), row['table'].strip())

# === Étape 3 : Vérifier les cycles ===
if not nx.is_directed_acyclic_graph(G):
    raise ValueError("❌ Le graphe des dépendances contient un cycle. Vérifiez le CSV.")

# === Étape 4 : Calcul des niveaux hiérarchiques ===
levels = {}
for node in nx.topological_sort(G):
    preds = list(G.predecessors(node))
    if not preds:
        levels[node] = 0
    else:
        levels[node] = max(levels[p] for p in preds) + 1

# Ajustement : recentrer les nœuds qui ont à la fois des prédécesseurs et des successeurs
for node in G.nodes():
    preds = list(G.predecessors(node))
    succs = list(G.successors(node))
    if preds and succs:
        pred_level = max(levels[p] for p in preds)
        succ_level = min(levels[s] for s in succs) if succs else pred_level + 1
        levels[node] = (pred_level + succ_level) / 2

# === Étape 5 : Affichage de l'ordre et des niveaux ===
print("\n=== Ordre topologique de création ===")
print(list(nx.topological_sort(G)))

print("\n=== Tables par niveau hiérarchique ===")
for level in sorted(set(levels.values())):
    tables = [t for t, lvl in levels.items() if lvl == level]
    print(f"Niveau {level:.1f} : {tables}")

# === Étape 6 : Visualisation du graphe (gauche → droite) ===
plt.figure(figsize=(14, 12))

x_spacing = 2.5
y_spacing = 2.5
pos = {}

# Calcul des positions uniques
unique_levels = sorted(set(levels.values()))
for level in unique_levels:
    same_level_nodes = [n for n, lvl in levels.items() if lvl == level]
    y_offset = -len(same_level_nodes) * y_spacing / 2
    for i, node in enumerate(same_level_nodes):
        pos[node] = (level * x_spacing, i * y_spacing + y_offset)

# Vérification : aucune table ne doit apparaître deux fois
duplicates = [n for n, count in pd.Series(list(pos.keys())).value_counts().items() if count > 1]
if duplicates:
    print(f"⚠️ Attention : doublons détectés dans le positionnement {duplicates}")
else:
    print("\n✅ Chaque table est positionnée une seule fois dans le graphe.")

# === Étape 7 : Dessin et export ===
nx.draw(
    G, pos,
    with_labels=True,
    node_size=3200,
    node_color="skyblue",
    font_size=9,
    font_weight='bold',
    arrows=True,
    arrowstyle='-|>',
    arrowsize=15
)

plt.title("Graphe des dépendances des tables (gauche → droite)")
plt.tight_layout()
plt.savefig("schema_graph/graphe_création_tables.jpeg", format="jpeg", dpi=300)
plt.close()

print("\n📁 Graphe enregistré sous : schema_graph/graphe_creation_tables.jpeg")
