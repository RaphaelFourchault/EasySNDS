import pandas as pd
import networkx as nx
import matplotlib.pyplot as plt

# Étape 1 : Charger les dépendances depuis le fichier CSV
df = pd.read_csv('schema_graph/dependencies.csv')

# Filtrer les lignes où les dépendances ne sont pas NaN
df = df.dropna(subset=['depends_on'])

# Étape 2 : Créer un graphe orienté
G = nx.DiGraph()

# Ajouter les arêtes du graphe
for _, row in df.iterrows():
    G.add_edge(row['depends_on'], row['table'])

# Étape 3 : Vérifier si le graphe contient des cycles
if not nx.is_directed_acyclic_graph(G):
    raise ValueError("Le graphe des dépendances contient un cycle. Les dépendances circulaires ne sont pas autorisées.")

# Étape 4 : Appliquer un tri topologique pour obtenir l'ordre de création
ordered_tables = list(nx.topological_sort(G))

# Étape 5 : Calculer les niveaux (les "waves") pour chaque table
levels = {}
for node in ordered_tables:
    predecessors = list(G.predecessors(node))
    if not predecessors:
        levels[node] = 0  # Pas de prédécesseur, niveau 0
    else:
        levels[node] = max([levels[p] for p in predecessors]) + 1  # Niveau du prédécesseur max + 1

# Groupement des tables par niveau
level_dict = {}
for table, level in levels.items():
    level_dict.setdefault(level, []).append(table)

# Affichage des niveaux dans la console
for level, tables in sorted(level_dict.items()):
    print(f"Tables pouvant être créées au niveau {level} : {tables}")

# Étape 6 : Visualiser le graphe avec des niveaux horizontaux (gauche à droite)
plt.figure(figsize=(12, 15))

# Tracer le graphe avec un layout hiérarchique inversé (gauche à droite)
pos = {}
x_spacing = 1  # Espacement horizontal entre les niveaux
y_spacing = 3  # Espacement vertical entre les nœuds d'un même niveau

# Positionner les tables selon leurs niveaux
for level, tables in sorted(level_dict.items()):
    y_offset = -len(tables) * y_spacing / 2  # Centrer les tables d'un même niveau
    for i, table in enumerate(tables):
        pos[table] = (level * x_spacing, i * y_spacing + y_offset)  # Tables à gauche -> droite (level sur axe x)

# Dessiner le graphe avec des flèches courbes
nx.draw(G, pos, with_labels=True, node_size=3000, node_color="skyblue", font_size=10, font_weight='bold', arrows=True)

# Sauvegarder le graphe sous forme d'image JPEG
plt.title("Graphe des dépendances des tables avec flèches courbes (gauche à droite)")
plt.savefig("schema_graph/graphe_création_tables.jpeg", format="jpeg")

# Fermeture de la figure pour éviter d'afficher dans certains environnements
plt.close()