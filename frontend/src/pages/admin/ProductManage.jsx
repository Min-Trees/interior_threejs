import React, { useEffect, useState } from 'react';
import { Plus, Edit2, Trash2, X, Search, CheckCircle, AlertCircle, Layers, Box } from 'lucide-react';
import api from '../../api/client';

const formatPrice = (amount) => {
  if (!amount) return '0 đ';
  return new Intl.NumberFormat('vi-VN').format(amount) + ' đ';
};

const ProductManage = () => {
  const [products, setProducts] = useState([]);
  const [categories, setCategories] = useState([]);
  const [loading, setLoading] = useState(true);
  const [modalOpen, setModalOpen] = useState(false);
  const [editingProduct, setEditingProduct] = useState(null);
  const [uploadingImage, setUploadingImage] = useState(false);
  const [uploadingModel, setUploadingModel] = useState(false);

  // SKU Variant Management modal state
  const [variantModalProduct, setVariantModalProduct] = useState(null);
  const [variants, setVariants] = useState([]);
  const [variantForm, setVariantForm] = useState({
    sku: '',
    colorName: '',
    materialName: '',
    dimensions: '',
    price: '',
    discountPrice: '',
    stockQuantity: 5,
    imageUrl: '',
  });

  const openVariantModal = async (product) => {
    setVariantModalProduct(product);
    setVariantForm({
      sku: `PQ-${product.id}-${Math.floor(100 + Math.random() * 899)}`,
      colorName: '',
      materialName: product.material || '',
      dimensions: product.dimensions || '',
      price: product.price || '',
      discountPrice: product.discountPrice || '',
      stockQuantity: 5,
      imageUrl: product.thumbnail || '',
    });
    try {
      const res = await api.get(`/products/${product.id}/variants`);
      if (res.success && res.data) setVariants(res.data);
    } catch (err) {
      setVariants([]);
    }
  };

  const handleAddVariant = async (e) => {
    e.preventDefault();
    if (!variantModalProduct) return;
    try {
      const payload = {
        ...variantForm,
        price: Number(variantForm.price),
        discountPrice: variantForm.discountPrice ? Number(variantForm.discountPrice) : null,
        stockQuantity: Number(variantForm.stockQuantity),
      };
      const res = await api.post(`/products/${variantModalProduct.id}/variants`, payload);
      if (res.success && res.data) {
        setVariants((prev) => [...prev, res.data]);
        setVariantForm((prev) => ({
          ...prev,
          sku: `PQ-${variantModalProduct.id}-${Math.floor(100 + Math.random() * 899)}`,
          colorName: '',
        }));
      }
    } catch (err) {
      alert(err.message || 'Không thể thêm biến thể SKU');
    }
  };

  const handleDeleteVariant = async (variantId) => {
    try {
      await api.delete(`/products/variants/${variantId}`);
      setVariants((prev) => prev.filter((v) => v.id !== variantId));
    } catch (err) {
      alert(err.message || 'Lỗi xóa biến thể');
    }
  };

  const handleModel3dUpload = async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const uploadData = new FormData();
    uploadData.append('file', file);
    try {
      setUploadingModel(true);
      const res = await api.post('/upload/model-3d', uploadData, {
        headers: { 'Content-Type': 'multipart/form-data' },
      });
      if (res.success && res.data?.url) {
        setFormData((prev) => ({ ...prev, model3dUrl: res.data.url }));
      }
    } catch (err) {
      alert('Tải mô hình 3D thất bại: ' + (err.message || 'Lỗi'));
    } finally {
      setUploadingModel(false);
    }
  };

  const handleFileUpload = async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const uploadData = new FormData();
    uploadData.append('file', file);
    try {
      setUploadingImage(true);
      const res = await api.post('/upload/image', uploadData, {
        headers: { 'Content-Type': 'multipart/form-data' },
      });
      if (res.success && res.data?.url) {
        setFormData((prev) => ({ ...prev, thumbnail: res.data.url }));
      }
    } catch (err) {
      alert('Tải ảnh thất bại: ' + (err.response?.data?.message || err.message));
    } finally {
      setUploadingImage(false);
    }
  };
  const [formData, setFormData] = useState({
    name: '',
    categoryId: '',
    price: '',
    discountPrice: '',
    stockQuantity: 10,
    material: '',
    dimensions: '',
    color: '',
    weight: '',
    thumbnail: '',
    model3dUrl: '',
    widthCm: '',
    heightCm: '',
    depthCm: '',
    description: '',
    isFeatured: false,
  });

  const fetchProducts = async () => {
    try {
      setLoading(true);
      const res = await api.get('/products?size=50');
      if (res.success && res.data) {
        setProducts(res.data.content || []);
      }
    } catch (err) {
      console.error('Error fetching products:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchProducts();
    api.get('/categories').then((res) => {
      if (res.success) setCategories(res.data || []);
    });
  }, []);

  const openCreateModal = () => {
    setEditingProduct(null);
    setFormData({
      name: '',
      categoryId: categories[0]?.id || '',
      price: '',
      discountPrice: '',
      stockQuantity: 10,
      material: '',
      dimensions: '',
      color: '',
      weight: '',
      thumbnail: '',
      model3dUrl: '',
      widthCm: '',
      heightCm: '',
      depthCm: '',
      description: '',
      isFeatured: false,
    });
    setModalOpen(true);
  };

  const openEditModal = (p) => {
    setEditingProduct(p);
    setFormData({
      name: p.name,
      categoryId: p.category?.id || '',
      price: p.price,
      discountPrice: p.discountPrice || '',
      stockQuantity: p.stockQuantity,
      material: p.material || '',
      dimensions: p.dimensions || '',
      color: p.color || '',
      weight: p.weight || '',
      thumbnail: p.thumbnail || '',
      model3dUrl: p.model3dUrl || '',
      widthCm: p.widthCm || '',
      heightCm: p.heightCm || '',
      depthCm: p.depthCm || '',
      description: p.description || '',
      isFeatured: p.isFeatured || false,
    });
    setModalOpen(true);
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      if (editingProduct) {
        await api.put(`/products/${editingProduct.id}`, formData);
        alert('Cập nhật sản phẩm thành công!');
      } else {
        await api.post('/products', formData);
        alert('Thêm sản phẩm mới thành công!');
      }
      setModalOpen(false);
      fetchProducts();
    } catch (err) {
      alert(err.message);
    }
  };

  const handleDelete = async (id) => {
    if (window.confirm('Bạn có chắc chắn muốn ngưng kinh doanh sản phẩm này?')) {
      try {
        await api.delete(`/products/${id}`);
        fetchProducts();
      } catch (err) {
        alert(err.message);
      }
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl font-extrabold text-stone-900 font-serif">Quản Lý Sản Phẩm Nội Thất</h1>
          <p className="text-xs text-stone-500 mt-1">
            Thêm, sửa, xóa và quản lý tồn kho, thông số kỹ thuật nội thất
          </p>
        </div>

        <button
          onClick={openCreateModal}
          className="bg-brand-600 hover:bg-brand-700 text-white text-xs font-bold px-4 py-2.5 rounded-xl shadow transition flex items-center gap-2"
        >
          <Plus className="w-4 h-4" /> Thêm Sản Phẩm Mới
        </button>
      </div>

      {/* Table */}
      <div className="bg-white rounded-2xl border border-stone-200/80 shadow-sm overflow-hidden">
        {loading ? (
          <div className="flex justify-center py-20">
            <div className="w-8 h-8 border-4 border-brand-500 border-t-transparent rounded-full animate-spin"></div>
          </div>
        ) : (
          <div className="overflow-x-auto">
            <table className="w-full text-xs text-left">
              <thead className="text-[11px] text-stone-400 uppercase bg-stone-50 border-b border-stone-100">
                <tr>
                  <th className="px-4 py-3">Sản phẩm</th>
                  <th className="px-4 py-3">Danh mục</th>
                  <th className="px-4 py-3">Giá bán</th>
                  <th className="px-4 py-3">Chất liệu</th>
                  <th className="px-4 py-3">Tồn kho</th>
                  <th className="px-4 py-3">Trạng thái</th>
                  <th className="px-4 py-3 text-right">Thao tác</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-stone-100 font-medium">
                {products.map((p) => (
                  <tr key={p.id} className="hover:bg-stone-50/60 transition">
                    <td className="px-4 py-3 flex items-center gap-3">
                      <img
                        src={p.thumbnail || 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?auto=format&fit=crop&w=100&q=80'}
                        alt=""
                        className="w-10 h-10 rounded-lg object-cover bg-stone-100 flex-shrink-0"
                      />
                      <div className="min-w-0">
                        <div className="font-bold text-stone-900 truncate max-w-xs">{p.name}</div>
                        <div className="text-[10px] text-stone-400 font-mono">ID: {p.id}</div>
                      </div>
                    </td>
                    <td className="px-4 py-3 text-stone-700">{p.category?.name || '-'}</td>
                    <td className="px-4 py-3">
                      <div className="font-bold text-brand-700 font-mono">
                        {formatPrice(p.discountPrice || p.price)}
                      </div>
                      {p.discountPrice && (
                        <div className="text-[10px] text-stone-400 line-through">
                          {formatPrice(p.price)}
                        </div>
                      )}
                    </td>
                    <td className="px-4 py-3 text-stone-600 max-w-[150px] truncate">{p.material || '-'}</td>
                    <td className="px-4 py-3 font-mono font-bold text-stone-800">{p.stockQuantity}</td>
                    <td className="px-4 py-3">
                      <span className={`px-2 py-0.5 rounded-full text-[10px] font-bold ${p.isActive ? 'bg-emerald-100 text-emerald-800' : 'bg-stone-100 text-stone-500'
                        }`}>
                        {p.isActive ? 'Đang bán' : 'Tạm ẩn'}
                      </span>
                    </td>
                    <td className="px-4 py-3 text-right space-x-1 whitespace-nowrap">
                      <button
                        onClick={() => openVariantModal(p)}
                        className="p-1.5 text-stone-500 hover:text-amber-600 rounded-lg hover:bg-amber-50"
                        title="Quản lý Biến thể SKU"
                      >
                        <Layers className="w-3.5 h-3.5" />
                      </button>
                      <button
                        onClick={() => openEditModal(p)}
                        className="p-1.5 text-stone-500 hover:text-brand-600 rounded-lg hover:bg-stone-100"
                        title="Chỉnh sửa"
                      >
                        <Edit2 className="w-3.5 h-3.5" />
                      </button>
                      <button
                        onClick={() => handleDelete(p.id)}
                        className="p-1.5 text-stone-500 hover:text-red-600 rounded-lg hover:bg-red-50"
                        title="Xóa"
                      >
                        <Trash2 className="w-3.5 h-3.5" />
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      {/* Modal Add / Edit Product */}
      {modalOpen && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-sm flex items-center justify-center p-4 overflow-y-auto">
          <div className="bg-white rounded-3xl max-w-2xl w-full p-6 space-y-5 my-8 animate-in fade-in zoom-in-95">
            <div className="flex items-center justify-between border-b pb-3">
              <h2 className="text-base font-bold text-stone-900 font-serif">
                {editingProduct ? 'Chỉnh Sửa Sản Phẩm' : 'Thêm Sản Phẩm Mới'}
              </h2>
              <button onClick={() => setModalOpen(false)} className="text-stone-400 hover:text-stone-700">
                <X className="w-5 h-5" />
              </button>
            </div>

            <form onSubmit={handleSubmit} className="space-y-4 text-xs">
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                <div className="sm:col-span-2">
                  <label className="font-semibold text-stone-700 block mb-1">Tên sản phẩm *</label>
                  <input
                    type="text"
                    required
                    value={formData.name}
                    onChange={(e) => setFormData({ ...formData, name: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                  />
                </div>

                <div>
                  <label className="font-semibold text-stone-700 block mb-1">Danh mục *</label>
                  <select
                    required
                    value={formData.categoryId}
                    onChange={(e) => setFormData({ ...formData, categoryId: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                  >
                    <option value="">-- Chọn danh mục --</option>
                    {categories.map((c) => (
                      <option key={c.id} value={c.id}>{c.name}</option>
                    ))}
                  </select>
                </div>

                <div>
                  <label className="font-semibold text-stone-700 block mb-1">Số lượng tồn kho *</label>
                  <input
                    type="number"
                    required
                    min="0"
                    value={formData.stockQuantity}
                    onChange={(e) => setFormData({ ...formData, stockQuantity: parseInt(e.target.value, 10) })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                  />
                </div>

                <div>
                  <label className="font-semibold text-stone-700 block mb-1">Giá niêm yết (VNĐ) *</label>
                  <input
                    type="number"
                    required
                    min="0"
                    value={formData.price}
                    onChange={(e) => setFormData({ ...formData, price: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                  />
                </div>

                <div>
                  <label className="font-semibold text-stone-700 block mb-1">Giá khuyến mãi (nếu có)</label>
                  <input
                    type="number"
                    min="0"
                    value={formData.discountPrice}
                    onChange={(e) => setFormData({ ...formData, discountPrice: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                  />
                </div>

                <div>
                  <label className="font-semibold text-stone-700 block mb-1">Chất liệu (Da bò Ý, Gỗ sồi...)</label>
                  <input
                    type="text"
                    value={formData.material}
                    onChange={(e) => setFormData({ ...formData, material: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                  />
                </div>

                <div>
                  <label className="font-semibold text-stone-700 block mb-1">Kích thước (Dài x Rộng x Cao)</label>
                  <input
                    type="text"
                    value={formData.dimensions}
                    onChange={(e) => setFormData({ ...formData, dimensions: e.target.value })}
                    placeholder="200cm x 90cm x 85cm"
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                  />
                </div>

                <div>
                  <label className="font-semibold text-stone-700 block mb-1">Màu sắc</label>
                  <input
                    type="text"
                    value={formData.color}
                    onChange={(e) => setFormData({ ...formData, color: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                  />
                </div>

                <div className="sm:col-span-2">
                  <label className="font-semibold text-stone-700 block mb-1">Ảnh đại diện sản phẩm (Thumbnail)</label>
                  <div className="flex flex-wrap items-center gap-3">
                    <input
                      type="text"
                      value={formData.thumbnail}
                      onChange={(e) => setFormData({ ...formData, thumbnail: e.target.value })}
                      placeholder="https://... hoặc tải ảnh từ máy tính"
                      className="flex-1 min-w-[200px] px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                    />
                    <label className="cursor-pointer px-4 py-2 bg-brand-600 hover:bg-brand-700 text-white font-bold rounded-xl transition shadow flex items-center gap-1.5 whitespace-nowrap">
                      <span>{uploadingImage ? 'Đang tải lên...' : '📁 Tải ảnh từ máy'}</span>
                      <input
                        type="file"
                        accept="image/*"
                        disabled={uploadingImage}
                        onChange={handleFileUpload}
                        className="hidden"
                      />
                    </label>
                    {formData.thumbnail && (
                      <img
                        src={formData.thumbnail}
                        alt="Preview"
                        className="w-10 h-10 object-cover rounded-xl border border-stone-200"
                        onError={(e) => { e.target.style.display = 'none'; }}
                      />
                    )}
                  </div>
                </div>

                <div className="sm:col-span-2">
                  <label className="font-semibold text-stone-700 block mb-1">Mô hình 3D (.glb / .gltf / .usdz) & Kích thước chuẩn 3D (cm)</label>
                  <div className="flex flex-wrap items-center gap-2 mb-2">
                    <input
                      type="text"
                      value={formData.model3dUrl}
                      onChange={(e) => setFormData({ ...formData, model3dUrl: e.target.value })}
                      placeholder="/uploads/models/... hoặc /models/furniture/..."
                      className="flex-1 min-w-[200px] px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl font-mono"
                    />
                    <label className="cursor-pointer px-4 py-2 bg-stone-800 hover:bg-stone-900 text-amber-300 font-bold rounded-xl transition shadow flex items-center gap-1.5 whitespace-nowrap">
                      <Box className="w-3.5 h-3.5" />
                      <span>{uploadingModel ? 'Đang tải 3D...' : 'Tải file .GLB/.GLTF'}</span>
                      <input
                        type="file"
                        accept=".glb,.gltf,.usdz"
                        disabled={uploadingModel}
                        onChange={handleModel3dUpload}
                        className="hidden"
                      />
                    </label>
                  </div>
                  <div className="grid grid-cols-3 gap-2">
                    <input
                      type="number"
                      step="0.1"
                      placeholder="Rộng (cm)"
                      value={formData.widthCm}
                      onChange={(e) => setFormData({ ...formData, widthCm: e.target.value })}
                      className="px-3 py-1.5 bg-stone-50 border border-stone-200 rounded-xl"
                    />
                    <input
                      type="number"
                      step="0.1"
                      placeholder="Cao (cm)"
                      value={formData.heightCm}
                      onChange={(e) => setFormData({ ...formData, heightCm: e.target.value })}
                      className="px-3 py-1.5 bg-stone-50 border border-stone-200 rounded-xl"
                    />
                    <input
                      type="number"
                      step="0.1"
                      placeholder="Sâu (cm)"
                      value={formData.depthCm}
                      onChange={(e) => setFormData({ ...formData, depthCm: e.target.value })}
                      className="px-3 py-1.5 bg-stone-50 border border-stone-200 rounded-xl"
                    />
                  </div>
                </div>

                <div className="sm:col-span-2">
                  <label className="font-semibold text-stone-700 block mb-1">Mô tả chi tiết</label>
                  <textarea
                    rows="3"
                    value={formData.description}
                    onChange={(e) => setFormData({ ...formData, description: e.target.value })}
                    className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                  />
                </div>

                <div className="flex items-center gap-2">
                  <input
                    type="checkbox"
                    id="isFeatured"
                    checked={formData.isFeatured}
                    onChange={(e) => setFormData({ ...formData, isFeatured: e.target.checked })}
                    className="w-4 h-4 text-brand-600 rounded"
                  />
                  <label htmlFor="isFeatured" className="font-semibold text-stone-700 cursor-pointer">
                    Sản phẩm nổi bật (Trang chủ)
                  </label>
                </div>
              </div>

              <div className="flex justify-end gap-3 pt-4 border-t">
                <button
                  type="button"
                  onClick={() => setModalOpen(false)}
                  className="px-4 py-2 rounded-xl bg-stone-100 hover:bg-stone-200 font-bold"
                >
                  Hủy
                </button>
                <button
                  type="submit"
                  className="px-5 py-2 rounded-xl bg-brand-600 hover:bg-brand-700 text-white font-bold shadow"
                >
                  {editingProduct ? 'Lưu thay đổi' : 'Thêm sản phẩm'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* Modal SKU Variants Manager */}
      {variantModalProduct && (
        <div className="fixed inset-0 z-50 bg-black/50 backdrop-blur-sm flex items-center justify-center p-4 overflow-y-auto">
          <div className="bg-white rounded-3xl max-w-2xl w-full p-6 space-y-5 my-8 shadow-2xl">
            <div className="flex items-center justify-between border-b pb-3">
              <div>
                <h2 className="text-base font-bold text-stone-900 font-serif">
                  Quản Lý Biến Thể SKU: {variantModalProduct.name}
                </h2>
                <p className="text-[11px] text-stone-500">Thêm tùy chọn màu sắc, chất liệu, kích thước và tồn kho riêng</p>
              </div>
              <button onClick={() => setVariantModalProduct(null)} className="text-stone-400 hover:text-stone-700">
                <X className="w-5 h-5" />
              </button>
            </div>

            {variants.length > 0 ? (
              <div className="space-y-2 max-h-48 overflow-y-auto pr-1">
                {variants.map((v) => (
                  <div key={v.id} className="flex items-center justify-between p-3 bg-stone-50 rounded-2xl border border-stone-200/70 text-xs">
                    <div>
                      <span className="font-mono font-bold text-brand-700 mr-2">{v.sku}</span>
                      <span className="font-bold text-stone-900">{v.colorName}</span>
                      <span className="text-stone-500 ml-2">({[v.materialName, v.dimensions].filter(Boolean).join(' • ')})</span>
                    </div>
                    <div className="flex items-center gap-3">
                      <span className="font-mono font-bold">{formatPrice(v.discountPrice || v.price)}</span>
                      <span className="px-2 py-0.5 rounded-full bg-stone-200 text-stone-800 font-mono text-[10px] font-bold">
                        Kho: {v.stockQuantity}
                      </span>
                      <button
                        onClick={() => handleDeleteVariant(v.id)}
                        className="text-rose-500 hover:text-rose-700 p-1"
                        title="Xóa biến thể"
                      >
                        <Trash2 className="w-3.5 h-3.5" />
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            ) : (
              <p className="text-xs text-stone-400 italic text-center py-3">Chưa có biến thể SKU nào cho sản phẩm này.</p>
            )}

            <form onSubmit={handleAddVariant} className="grid grid-cols-2 sm:grid-cols-3 gap-3 pt-3 border-t text-xs">
              <div>
                <label className="font-semibold text-stone-700 block mb-1">Mã SKU *</label>
                <input
                  type="text"
                  required
                  value={variantForm.sku}
                  onChange={(e) => setVariantForm({ ...variantForm, sku: e.target.value })}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl font-mono uppercase"
                />
              </div>
              <div>
                <label className="font-semibold text-stone-700 block mb-1">Màu sắc *</label>
                <input
                  type="text"
                  required
                  placeholder="VD: Nâu Cognac"
                  value={variantForm.colorName}
                  onChange={(e) => setVariantForm({ ...variantForm, colorName: e.target.value })}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                />
              </div>
              <div>
                <label className="font-semibold text-stone-700 block mb-1">Chất liệu</label>
                <input
                  type="text"
                  value={variantForm.materialName}
                  onChange={(e) => setVariantForm({ ...variantForm, materialName: e.target.value })}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                />
              </div>
              <div>
                <label className="font-semibold text-stone-700 block mb-1">Kích thước</label>
                <input
                  type="text"
                  value={variantForm.dimensions}
                  onChange={(e) => setVariantForm({ ...variantForm, dimensions: e.target.value })}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                />
              </div>
              <div>
                <label className="font-semibold text-stone-700 block mb-1">Giá bán (VNĐ) *</label>
                <input
                  type="number"
                  required
                  min="1"
                  value={variantForm.price}
                  onChange={(e) => setVariantForm({ ...variantForm, price: e.target.value })}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl font-mono"
                />
              </div>
              <div>
                <label className="font-semibold text-stone-700 block mb-1">Tồn kho *</label>
                <input
                  type="number"
                  required
                  min="0"
                  value={variantForm.stockQuantity}
                  onChange={(e) => setVariantForm({ ...variantForm, stockQuantity: e.target.value })}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl font-mono"
                />
              </div>
              <div className="col-span-2 sm:col-span-3 flex justify-end gap-2 pt-2">
                <button
                  type="submit"
                  className="px-4 py-2 bg-brand-600 hover:bg-brand-700 text-white font-bold rounded-xl shadow flex items-center gap-1"
                >
                  <Plus className="w-3.5 h-3.5" /> Thêm Biến Thể SKU
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
};

export default ProductManage;
