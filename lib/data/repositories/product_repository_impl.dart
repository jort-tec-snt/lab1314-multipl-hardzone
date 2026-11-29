import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../local/product_local_datasource.dart';
import '../remote/product_api_service.dart';

/// Estrategia "offline-first": la app siempre lee de SQLite y la API solo
/// alimenta la base local.
class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl(this._local, this._api);

  final ProductLocalDataSource _local;
  final ProductApiService _api;

  @override
  Future<List<Product>> getProducts({String search = '', String? category}) =>
      _local.query(search: search, category: category);

  @override
  Future<Product> create(Product product) async {
    final id = await _local.insert(product);
    return product.copyWith(id: id);
  }

  @override
  Future<void> update(Product product) => _local.update(product);

  @override
  Future<void> delete(int id) => _local.softDelete(id);

  @override
  Future<void> restore(int id) => _local.restore(id);

  @override
  Future<int> syncFromApi() async {
    final remote = await _api.fetchCatalog();
    return _local.insertMissing(remote);
  }
}
