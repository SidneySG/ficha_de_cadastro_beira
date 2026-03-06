
import math

def polygon_area(coords):
    # Convert degrees to radians
    def deg_to_rad(deg):
        return deg * math.pi / 180

    # Convert coordinates to radians
    coords_rad = [(deg_to_rad(lat), deg_to_rad(lon)) for lat, lon in coords]

    # Radius of the Earth in meters
    R = 6378137

    # Area calculation using the spherical excess formula
    def area_of_polygon(coords):
        print("The cords verts ", coords)
        n = len(coords)
        area = 0.0
        for i in range(n):
            lat1, lon1 = coords[i]
            lat2, lon2 = coords[(i + 1) % n]
            area += (lon2 - lon1) * (2 + math.sin(lat1) + math.sin(lat2))
        area = abs(area) * (R ** 2) / 2
        return area

    return area_of_polygon(coords_rad)

# Example polygon coordinates (latitude, longitude)
polygon_coords = [
    (37.42224395603413, -122.08466436713935),
    (37.42154233346211, -122.08443000912666),
    (37.421712480868024, -122.08359315991402)
]

# Calculate the area of the polygon
polygon_area_m2 = polygon_area(polygon_coords)
polygon_area_m2


def area(vertices):
    n = len(vertices) 
    a = 0.0
    for i in range(n):
        j = (i + 1) % n
        a += abs(vertices[i][0] * vertices[j][1]-vertices[j][0] * vertices[i][1])
    result = a / 2.0
    return abs(result)

print(polygon_area_m2)
print(area([[-122.08466436713935, 37.42224395603413], [-122.08443000912666, 37.42154233346211], [-122.08359315991402, 37.421712480868024]]))