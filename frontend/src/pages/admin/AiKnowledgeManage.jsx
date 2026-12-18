import React, { useEffect, useState } from 'react';
import { Bot, Plus, Trash2, RefreshCw, Sparkles, BookOpen, FileText, Upload } from 'lucide-react';
import api from '../../api/client';
import useToast from '../../context/ToastContext';

const AiKnowledgeManage = () => {
  const { toast, confirm: confirmDialog } = useToast();
  const [activeTab, setActiveTab] = useState('docs'); // 'docs' | 'faqs'
  const [docs, setDocs] = useState([]);
  const [docForm, setDocForm] = useState({ title: '', category: 'CHÍNH SÁCH', content: '' });
  const [uploadingDoc, setUploadingDoc] = useState(false);

  const [faqs, setFaqs] = useState({});
  const [loading, setLoading] = useState(true);
  const [keyword, setKeyword] = useState('');
  const [answer, setAnswer] = useState('');
  const [syncing, setSyncing] = useState(false);
  const [debugQuery, setDebugQuery] = useState('Sofa da Ý cho phòng khách hiện đại');
  const [debugTopK, setDebugTopK] = useState(4);
  const [debugResult, setDebugResult] = useState(null);
  const [debugging, setDebugging] = useState(false);

  const fetchAll = async () => {
    try {
      setLoading(true);
      const [faqRes, docRes] = await Promise.all([
        api.get('/chat/faqs'),
        api.get('/chat/knowledge'),
      ]);
      if (faqRes.success && faqRes.data) setFaqs(faqRes.data);
      if (docRes.success && docRes.data) setDocs(docRes.data);
    } catch (err) {
      console.error('Lỗi tải dữ liệu tri thức AI:', err);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    fetchAll();
  }, []);

  const handleSaveDoc = async (e) => {
    e.preventDefault();
    try {
      const res = await api.post('/chat/admin/knowledge', docForm);
      if (res.success && res.data) {
        setDocs((prev) => [res.data, ...prev]);
        setDocForm({ title: '', category: 'CHÍNH SÁCH', content: '' });
        toast.success('Đã nạp tài liệu tri thức vào Vector RAG!')
      }
    } catch (err) {
      toast.error(err.message || 'Không thể nạp tài liệu')
    }
  };

  const handleUploadKnowledgeFile = async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const fd = new FormData();
    fd.append('file', file);
    fd.append('category', docForm.category || 'CẨM NANG');
    try {
      setUploadingDoc(true);
      const res = await api.post('/chat/admin/knowledge/upload', fd, {
        headers: { 'Content-Type': 'multipart/form-data' },
      });
      if (res.success && res.data) {
        setDocs((prev) => [res.data, ...prev]);
        toast.success('Đã đọc tệp văn bản và lập chỉ mục Vector RAG thành công!')
      }
    } catch (err) {
      toast.error(err.message || 'Không thể tải tệp')
    } finally {
      setUploadingDoc(false);
    }
  };

  const handleDeleteDoc = async (id) => {
    if (!await confirmDialog('Xóa tài liệu tri thức này khỏi kho RAG?')) return;
    try {
      await api.delete(`/chat/admin/knowledge/${id}`);
      setDocs((prev) => prev.filter((d) => d.id !== id));
    } catch (err) {
      toast.error(err.message || 'Lỗi xóa tài liệu')
    }
  };

  const handleSaveFaq = async (e) => {
    e.preventDefault();
    if (!keyword.trim() || !answer.trim()) return;
    try {
      const res = await api.post('/chat/admin/faqs', { keyword, answer });
      if (res.success && res.data) {
        setFaqs(res.data);
        setKeyword('');
        setAnswer('');
        toast.success('Đã cập nhật tri thức FAQ cho AI!')
      }
    } catch (err) {
      toast.error(err.message || 'Không thể lưu FAQ')
    }
  };

  const handleDeleteFaq = async (kw) => {
    if (!await confirmDialog(`Xóa từ khóa FAQ "${kw}"?`)) return;
    try {
      const res = await api.delete(`/chat/admin/faqs?keyword=${encodeURIComponent(kw)}`);
      if (res.success && res.data) setFaqs(res.data);
    } catch (err) {
      toast.error(err.message || 'Lỗi xóa FAQ')
    }
  };

  const handleSyncVectors = async () => {
    try {
      setSyncing(true);
      const res = await api.post('/ai/sync-embeddings');
      toast.success(res.message || 'Đã đồng bộ Vector Embeddings thành công!')
    } catch (err) {
      toast.error(err.message || 'Lỗi đồng bộ Vector')
    } finally {
      setSyncing(false);
    }
  };

  const handleDebugContext = async (e) => {
    e.preventDefault();
    if (!debugQuery.trim()) return;
    setDebugging(true); setDebugResult(null);
    try {
      const res = await api.get('/chat/admin/rag/debug-context', {
        params: { query: debugQuery, topK: debugTopK },
      });
      if (res.success) setDebugResult(res.data);
    } catch (err) {
      toast.error(err.message || 'Không truy xuất được RAG context')
    } finally {
      setDebugging(false);
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="text-xl sm:text-2xl font-bold text-stone-900 font-serif flex items-center gap-2">
            <Bot className="w-6 h-6 text-brand-600" /> Quản Trị Tri Thức AI & Vector RAG
          </h1>
          <p className="text-xs text-stone-500 mt-0.5">
            Nạp tài liệu chính sách/bảo dưỡng vào Vector Index, quản lý FAQ và tái lập chỉ mục sản phẩm
          </p>
        </div>

        <button
          onClick={handleSyncVectors}
          disabled={syncing}
          className="px-4 py-2 bg-stone-900 hover:bg-stone-800 text-amber-300 text-xs font-bold rounded-xl shadow flex items-center gap-2 transition disabled:opacity-50"
        >
          <RefreshCw className={`w-4 h-4 ${syncing ? 'animate-spin' : ''}`} />
          <span>{syncing ? 'Đang lập chỉ mục...' : 'Đồng Bộ Vector RAG Toàn Bộ Sản Phẩm'}</span>
        </button>
      </div>

      {/* Tabs */}
      <div className="flex gap-2 border-b border-stone-200 pb-3 text-xs font-bold">
        <button
          onClick={() => setActiveTab('docs')}
          className={`px-4 py-2 rounded-xl transition ${activeTab === 'docs' ? 'bg-brand-600 text-white shadow' : 'bg-white text-stone-600 border border-stone-200'}`}
        >
          📚 Tài Liệu Tri Thức RAG ({docs.length})
        </button>
        <button
          onClick={() => setActiveTab('faqs')}
          className={`px-4 py-2 rounded-xl transition ${activeTab === 'faqs' ? 'bg-brand-600 text-white shadow' : 'bg-white text-stone-600 border border-stone-200'}`}
        >
          ⚡ Câu Hỏi Thường Gặp FAQ ({Object.keys(faqs).length})
        </button>
        <button
          onClick={() => setActiveTab('debug')}
          className={`px-4 py-2 rounded-xl transition ${activeTab === 'debug' ? 'bg-brand-600 text-white shadow' : 'bg-white text-stone-600 border border-stone-200'}`}
        >
          🔍 Debug RAG Context
        </button>
      </div>

      {activeTab === 'docs' ? (
        <div className="space-y-6">
          <form onSubmit={handleSaveDoc} className="bg-white p-6 rounded-3xl border border-stone-200 shadow-sm space-y-4 text-xs">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <h2 className="text-sm font-bold text-stone-900 font-serif flex items-center gap-2">
                <FileText className="w-4 h-4 text-brand-600" /> Nạp Tài Liệu Mới Cho AI RAG
              </h2>
              <label className="cursor-pointer px-3.5 py-1.5 bg-amber-50 hover:bg-amber-100 text-amber-900 border border-amber-300 rounded-xl font-bold flex items-center gap-1.5 transition">
                <Upload className="w-3.5 h-3.5" />
                <span>{uploadingDoc ? 'Đang xử lý tệp...' : 'Nhập từ tệp .TXT / .MD'}</span>
                <input
                  type="file"
                  accept=".txt,.md,.csv"
                  disabled={uploadingDoc}
                  onChange={handleUploadKnowledgeFile}
                  className="hidden"
                />
              </label>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              <div className="md:col-span-2">
                <label className="font-semibold text-stone-700 block mb-1">Tiêu đề tài liệu *</label>
                <input
                  type="text"
                  required
                  placeholder="VD: Quy trình bảo quản gỗ óc chó mùa nồm ẩm"
                  value={docForm.title}
                  onChange={(e) => setDocForm({ ...docForm, title: e.target.value })}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                />
              </div>
              <div>
                <label className="font-semibold text-stone-700 block mb-1">Phân loại</label>
                <select
                  value={docForm.category}
                  onChange={(e) => setDocForm({ ...docForm, category: e.target.value })}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                >
                  <option value="CHÍNH SÁCH">CHÍNH SÁCH</option>
                  <option value="BẢO DƯỠNG">BẢO DƯỠNG</option>
                  <option value="PHONG THỦY">PHONG THỦY</option>
                  <option value="CẨM NANG">CẨM NANG</option>
                </select>
              </div>
              <div className="md:col-span-3">
                <label className="font-semibold text-stone-700 block mb-1">Nội dung chi tiết (AI sẽ truy xuất đoạn này theo Cosine Similarity) *</label>
                <textarea
                  rows="3"
                  required
                  value={docForm.content}
                  onChange={(e) => setDocForm({ ...docForm, content: e.target.value })}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                />
              </div>
            </div>

            <div className="flex justify-end">
              <button type="submit" className="px-5 py-2 bg-brand-600 hover:bg-brand-700 text-white font-bold rounded-xl shadow flex items-center gap-1.5">
                <Plus className="w-4 h-4" /> Nạp Vào Kho Tri Thức RAG
              </button>
            </div>
          </form>

          <div className="bg-white rounded-3xl border border-stone-200 shadow-sm divide-y divide-stone-100">
            {docs.map((d) => (
              <div key={d.id} className="p-5 flex items-start justify-between gap-4 hover:bg-stone-50/70 transition text-xs">
                <div className="space-y-1">
                  <div className="flex items-center gap-2">
                    <span className="px-2 py-0.5 rounded-full bg-brand-50 text-brand-700 font-bold text-[10px] border border-brand-200">
                      {d.category}
                    </span>
                    <h3 className="font-bold text-stone-900">{d.title}</h3>
                  </div>
                  <p className="text-stone-600 leading-relaxed">{d.content}</p>
                </div>
                <button
                  onClick={() => handleDeleteDoc(d.id)}
                  className="p-1.5 text-stone-400 hover:text-rose-600 rounded-lg hover:bg-rose-50"
                  title="Xóa tài liệu"
                >
                  <Trash2 className="w-4 h-4" />
                </button>
              </div>
            ))}
          </div>
        </div>
      ) : activeTab === 'faqs' ? (
        <div className="space-y-6">
          <form onSubmit={handleSaveFaq} className="bg-white p-6 rounded-3xl border border-stone-200 shadow-sm space-y-4 text-xs">
            <h2 className="text-sm font-bold text-stone-900 font-serif flex items-center gap-2">
              <BookOpen className="w-4 h-4 text-brand-600" /> Thêm / Cập Nhật Kiến Thức FAQ Nhanh
            </h2>
            <div className="grid grid-cols-1 md:grid-cols-3 gap-4">
              <div>
                <label className="font-semibold text-stone-700 block mb-1">Từ khóa kích hoạt *</label>
                <input
                  type="text"
                  required
                  placeholder="VD: trả góp 0%"
                  value={keyword}
                  onChange={(e) => setKeyword(e.target.value)}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                />
              </div>
              <div className="md:col-span-2">
                <label className="font-semibold text-stone-700 block mb-1">Nội dung câu trả lời chuẩn (hỗ trợ Markdown) *</label>
                <textarea
                  rows="2"
                  required
                  placeholder="VD: Phú Quý hỗ trợ trả góp 0% lãi suất kỳ hạn 3, 6, 12 tháng..."
                  value={answer}
                  onChange={(e) => setAnswer(e.target.value)}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl"
                />
              </div>
            </div>
            <div className="flex justify-end">
              <button
                type="submit"
                className="px-5 py-2 bg-brand-600 hover:bg-brand-700 text-white font-bold rounded-xl shadow flex items-center gap-1.5"
              >
                <Plus className="w-4 h-4" /> Lưu Tri Thức FAQ
              </button>
            </div>
          </form>

          <div className="bg-white rounded-3xl border border-stone-200 shadow-sm overflow-hidden">
            {loading ? (
              <div className="py-16 flex justify-center">
                <div className="w-8 h-8 border-4 border-brand-500 border-t-transparent rounded-full animate-spin"></div>
              </div>
            ) : (
              <div className="divide-y divide-stone-100">
                {Object.entries(faqs).map(([kw, ans]) => (
                  <div key={kw} className="p-5 flex items-start justify-between gap-4 hover:bg-stone-50/70 transition text-xs">
                    <div className="space-y-1">
                      <span className="inline-flex items-center gap-1 px-2.5 py-0.5 rounded-full bg-amber-100 text-amber-900 font-mono font-bold text-[11px]">
                        <Sparkles className="w-3 h-3" /> {kw}
                      </span>
                      <p className="text-stone-700 whitespace-pre-line leading-relaxed pt-1">{ans}</p>
                    </div>
                    <button
                      onClick={() => handleDeleteFaq(kw)}
                      className="p-1.5 text-stone-400 hover:text-rose-600 rounded-lg hover:bg-rose-50 transition"
                      title="Xóa FAQ"
                    >
                      <Trash2 className="w-4 h-4" />
                    </button>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
      ) : (
        <div className="space-y-5">
          <form onSubmit={handleDebugContext} className="bg-white p-6 rounded-3xl border border-stone-200 shadow-sm space-y-4 text-xs">
            <h2 className="text-sm font-bold text-stone-900 font-serif flex items-center gap-2">
              <Sparkles className="w-4 h-4 text-purple-600" /> Xem Context RAG Thực Tế Gửi Cho LLM
            </h2>
            <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
              <div className="md:col-span-3">
                <label className="font-semibold text-stone-700 block mb-1">Câu hỏi thử nghiệm</label>
                <input value={debugQuery} onChange={(e) => setDebugQuery(e.target.value)}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl" />
              </div>
              <div>
                <label className="font-semibold text-stone-700 block mb-1">Top K</label>
                <input type="number" min="1" max="10" value={debugTopK} onChange={(e) => setDebugTopK(Number(e.target.value))}
                  className="w-full px-3 py-2 bg-stone-50 border border-stone-200 rounded-xl" />
              </div>
            </div>
            <button type="submit" disabled={debugging}
              className="px-5 py-2 bg-purple-600 hover:bg-purple-700 text-white font-bold rounded-xl shadow disabled:opacity-50">
              {debugging ? 'Đang truy xuất...' : 'Chạy Debug'}
            </button>
          </form>

          {debugResult && (
            <div className="space-y-4">
              <div className="bg-stone-900 text-emerald-300 p-5 rounded-3xl text-xs whitespace-pre-wrap font-mono max-h-96 overflow-y-auto">
                {typeof debugResult.context === 'string' ? debugResult.context : JSON.stringify(debugResult, null, 2)}
              </div>
              {Array.isArray(debugResult.retrieved) && (
                <div className="bg-white rounded-3xl border border-stone-200 divide-y divide-stone-100">
                  <p className="px-4 py-2 text-[11px] text-stone-500">Số sản phẩm truy xuất: {debugResult.retrieved.length} — Độ dài context: {debugResult.contextLength} ký tự</p>
                  {debugResult.retrieved.map((p) => (
                    <div key={p.id} className="p-4 text-xs font-bold text-stone-900">
                      #{p.id} — {p.name}
                    </div>
                  ))}
                </div>
              )}
            </div>
          )}
        </div>
      )}
    </div>
  );
};

export default AiKnowledgeManage;