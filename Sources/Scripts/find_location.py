import numpy
import json
import sys

def main() -> None:

    # Read provided object from stdin
    edges = json.load(sys.stdin)
    edge_count = len(edges)
    nodes: set[str] = set()

    # Collect nodes to check count
    for edge in edges:
        nodes.add(edge["id"])

        # Check if source and destination fields exists
        if "source" in edge:
            nodes.add(edge["source"])
        if "destination" in edge:
            nodes.add(edge["destination"])

    # Create a new empty matrix to store values
    matrix      = numpy.zeros(shape=[edge_count, len(nodes)], dtype=complex)
    coordinates = numpy.zeros(shape=[edge_count, 1], dtype=complex) 

    # Map known ids to their matrix index
    id_to_index: dict[str, int] = {}
    index_to_id: list[str] = []
    for (i, node) in enumerate(nodes):
        id_to_index[node] = i
        index_to_id.append(node)

    # Add each edge individually
    for (i, edge) in enumerate(edges):

        # Check the edge type
        id          = edge["id"]
        type        = edge["type"]
        coordinate  = edge.get("coordinate",    None)
        source      = edge.get("source",        None)
        destination = edge.get("destination",   None)

        # Handle the different edge types
        match type:
            case "absolute":
                matrix[i, id_to_index[id]] = 1
                coordinates[i, 0] = complex(coordinate["x"], coordinate["y"])
            case "relative":
                matrix[i, id_to_index[id]] = 1
                matrix[i, id_to_index[source]] = -1
                coordinates[i, 0] = complex(coordinate["x"], coordinate["y"])
            case "between":
                matrix[i, id_to_index[id]] = 2
                matrix[i, id_to_index[source]] = -1
                matrix[i, id_to_index[destination]] = -1
                coordinates[i, 0] = 0
            case _:
                break

    # Find the solution
    x, _, _, _ = numpy.linalg.lstsq(matrix, coordinates)

    # Convert the solution back to ids to coordinates
    result: dict[str, dict[str, int]] = {}
    for i in range(len(id_to_index)):
        result[index_to_id[i]] = {
            "x": round(x[i, 0].real),
            "y": round(x[i, 0].imag),
        }

    # Output result
    print(json.dumps(result))

if __name__ == "__main__":
    main()

