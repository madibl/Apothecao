class_name HerbCatalog

## Loads every HerbData in res://resources/herbs/.
## Add a new herb by dropping a .tres there; no code changes needed.

const HERB_DIR := "res://resources/herbs/"

static var _cache: Array[HerbData] = []


static func all() -> Array[HerbData]:
	if _cache.is_empty():
		for file in ResourceLoader.list_directory(HERB_DIR):
			var herb := load(HERB_DIR + file) as HerbData
			if herb != null:
				_cache.append(herb)
	return _cache
