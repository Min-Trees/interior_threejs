import React, { useEffect, useState } from 'react';
import { MapPinned, Plus, Trash2, Star, Pencil } from 'lucide-react';
import api from '../api/client';
import useToast from '../context/ToastContext';

const EMPTY = { label: '', recipientName: '', recipientPhone: '', addressLine: '', ward: '', district: '', city: '', isDefault: false };

/** Sổ địa chỉ giao hàng — dùng trong Hồ sơ và có thể tái dùng ở Checkout. */
const AddressBook = () => {
  const { toast, confirm: confirmDialog } = useToast();
  const [addresses, setAddresses] = useState([]);
  const [form, setForm] = useState(EMPTY);
  const [editingId, setEditingId] = useState(null);
  const [showForm, setShowForm] = useState(false);

  const fetchAddresses = async () => {
    try {
      const res = await api.get('/addresses');
      if (res.success && res.data) setAddresses(res.data);
    } catch (err) {
      console.error('Không tải được sổ địa chỉ:', err);
    }
  };

  useEffect(() => { fetchAddresses(); }, []);

  const handleSubmit = async (e) => {
    e.preventDefault();
    try {
      if (editingId) {
        await api.put(`/addresses/${editingId}`, form);
      } else {
        await api.post('/addresses', form);
      }
      setForm(EMPTY);
      setEditingId(null);
      setShowForm(false);
      await fetchAddresses();
    } catch (err) {
      toast.error(err.message || 'Không thể lưu địa chỉ')
    }
  };

  const handleDelete = async (id) => {
    if (!await confirmDialog('Xóa địa chỉ này?')) return;
    try {
      await api.delete(`/addresses/${id}`);
      await fetchAddresses();
    } catch (err) {
      toast.error(err.message || 'Không thể xóa địa chỉ')
    }
  };

  const handleDefault = async (id) => {
    try {
      await api.put(`/addresses/${id}/default`);
      await fetchAddresses();
    } catch (err) {
      toast.error(err.message || 'Không thể đặt địa chỉ mặc định')
    }
  };

  const startEdit = (a) => {
    setForm({
      label: a.label, recipientName: a.recipientName, recipientPhone: a.recipientPhone,
      addressLine: a.addressLine, ward: a.ward || '', district: a.district || '',
      city: a.city || '', isDefault: a.isDefault,
    });
    setEditingId(a.id);
    setShowForm(true);
  };

  return (
    <div className="bg-white p-6 rounded-3xl border border-stone-200 shadow-sm space-y-4 md:col-span-2">
      <div className="flex items-center justify-between">
        <h2 className="text-base font-bold text-stone-900 flex items-center gap-2 font-serif">
          <MapPinned className="w-4 h-4 text-brand-600" /> Sổ Địa Chỉ Giao Hàng
        </h2>
        <button
          type="button"
          onClick={() => { setForm(EMPTY); setEditingId(null); setShowForm((s) => !s); }}
          className="px-3 py-1.5 bg-brand-50 hover:bg-brand-100 text-brand-700 border border-brand-200 rounded-xl text-xs font-bold flex items-center gap-1"
        >
          <Plus size={14} /> Thêm địa chỉ
        </button>
      </div>

      {showForm && (
        <form onSubmit={handleSubmit} className="bg-stone-50 p-4 rounded-2xl border border-stone-200 grid grid-cols-1 sm:grid-cols-2 gap-3 text-xs">
          <input required placeholder="Tên địa chỉ (Nhà, Công ty...)" value={form.label}
            onChange={(e) => setForm({ ...form, label: e.target.value })}
            className="px-3 py-2 bg-white border border-stone-200 rounded-xl" />
          <input required placeholder="Người nhận" value={form.recipientName}
            onChange={(e) => setForm({ ...form, recipientName: e.target.value })}
            className="px-3 py-2 bg-white border border-stone-200 rounded-xl" />
          <input required placeholder="Số điện thoại" value={form.recipientPhone}
            onChange={(e) => setForm({ ...form, recipientPhone: e.target.value })}
            className="px-3 py-2 bg-white border border-stone-200 rounded-xl" />
          <input required placeholder="Số nhà, tên đường" value={form.addressLine}
            onChange={(e) => setForm({ ...form, addressLine: e.target.value })}
            className="px-3 py-2 bg-white border border-stone-200 rounded-xl" />
          <input placeholder="Phường/Xã" value={form.ward} onChange={(e) => setForm({ ...form, ward: e.target.value })}
            className="px-3 py-2 bg-white border border-stone-200 rounded-xl" />
          <input placeholder="Quận/Huyện" value={form.district} onChange={(e) => setForm({ ...form, district: e.target.value })}
            className="px-3 py-2 bg-white border border-stone-200 rounded-xl" />
          <input placeholder="Tỉnh/Thành phố" value={form.city} onChange={(e) => setForm({ ...form, city: e.target.value })}
            className="px-3 py-2 bg-white border border-stone-200 rounded-xl" />
          <label className="flex items-center gap-2 font-semibold text-stone-700">
            <input type="checkbox" checked={form.isDefault}
              onChange={(e) => setForm({ ...form, isDefault: e.target.checked })}
              className="w-4 h-4 text-brand-600" />
            Đặt làm mặc định
          </label>
          <div className="sm:col-span-2 flex gap-2">
            <button type="submit" className="px-4 py-2 bg-brand-600 hover:bg-brand-700 text-white font-bold rounded-xl">
              {editingId ? 'Lưu thay đổi' : 'Thêm địa chỉ'}
            </button>
            <button type="button" onClick={() => { setShowForm(false); setForm(EMPTY); setEditingId(null); }}
              className="px-4 py-2 bg-stone-200 hover:bg-stone-300 text-stone-700 font-bold rounded-xl">
              Hủy
            </button>
          </div>
        </form>
      )}

      {addresses.length === 0 ? (
        <p className="text-xs text-stone-400 py-2">Chưa có địa chỉ nào. Thêm để checkout nhanh hơn.</p>
      ) : (
        <div className="grid grid-cols-1 sm:grid-cols-2 gap-3">
          {addresses.map((a) => (
            <div key={a.id} className={`p-3 rounded-2xl border text-xs ${a.isDefault ? 'border-amber-400 bg-amber-50/60' : 'border-stone-200 bg-stone-50'}`}>
              <div className="flex items-center justify-between mb-1">
                <span className="font-bold text-stone-900 flex items-center gap-1">
                  {a.isDefault && <Star size={12} className="text-amber-500 fill-amber-500" />} {a.label}
                </span>
                <div className="flex gap-1">
                  <button onClick={() => startEdit(a)} title="Sửa" className="p-1 text-stone-400 hover:text-brand-600"><Pencil size={13} /></button>
                  <button onClick={() => handleDelete(a.id)} title="Xóa" className="p-1 text-stone-400 hover:text-rose-600"><Trash2 size={13} /></button>
                </div>
              </div>
              <p className="font-semibold text-stone-800">{a.recipientName} — {a.recipientPhone}</p>
              <p className="text-stone-600">{a.fullAddress}</p>
              {!a.isDefault && (
                <button onClick={() => handleDefault(a.id)} className="mt-2 text-[11px] font-bold text-brand-600 hover:underline">
                  Đặt làm mặc định
                </button>
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  );
};

export default AddressBook;