abstract class Repository<T> {
  Future<void> saveAll(List<T> items);
  Future<List<T>> loadAll();
}

typedef JsonSerializer<T> = Map<String, dynamic> Function(T item);
typedef JsonDeserializer<T> = T Function(Map<String, dynamic> json);
