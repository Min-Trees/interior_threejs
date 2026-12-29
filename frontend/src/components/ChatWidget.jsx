import React, { useState, useEffect, useRef } from 'react';
import { Bot, X, Send, Sparkles, RefreshCw, ShoppingBag, ExternalLink, Mic, MicOff, Calendar, Check, CheckCircle2, Image as ImageIcon, Volume2, History, ChevronLeft } from 'lucide-react';
import ReactMarkdown from 'react-markdown';
import { Link } from 'react-router-dom';
import api from '../api/client';
import { useCart } from '../context/CartContext';
import { useAuth } from '../context/AuthContext';
import useToast from '../context/ToastContext';
import { FALLBACK_PRODUCT_IMAGE, handleProductImageError } from '../utils/imageFallback';

const formatPrice = (amount) => {
  if (!amount) return '0 đ';
  return new Intl.NumberFormat('vi-VN').format(amount) + ' đ';
};

const SUGGESTIONS = [
  "Tư vấn sofa da Ý cho phòng khách hiện đại",
  "Tìm bàn ăn gỗ óc chó cho gia đình 6 người",
  "Nội thất phòng ngủ tầm giá 20-25 triệu",
  "Bàn làm việc thông minh nâng hạ điện tử",
];

const ChatWidget = () => {
  const { toast, confirm: confirmDialog } = useToast();
  const [isOpen, setIsOpen] = useState(false);
  const [messages, setMessages] = useState([]);
  const [inputMessage, setInputMessage] = useState('');
  const [loading, setLoading] = useState(false);
  const [sessionId, setSessionId] = useState(() => localStorage.getItem('phuquy_chat_session') || null);
  const [sessions, setSessions] = useState([]);
  const [showHistory, setShowHistory] = useState(false);
  const [loadingHistory, setLoadingHistory] = useState(false);
  const [isListening, setIsListening] = useState(false);
  const [appointmentModalOpen, setAppointmentModalOpen] = useState(false);
  const [selectedImage, setSelectedImage] = useState(null);
  const [imagePreview, setImagePreview] = useState(null);
  const fileInputRef = useRef(null);

  // Appointment Form state
  const { user } = useAuth();
  const [appointForm, setAppointForm] = useState({
    customerName: '',
    phone: '',
    appointmentDate: '',
    appointmentTime: 'Sáng (9h - 11h30)',
    note: '',
  });
  const [appointSuccess, setAppointSuccess] = useState(false);

  const messagesContainerRef = useRef(null);
  const autoScrollRef = useRef(false);
  const recognitionRef = useRef(null);
  const { addToCart } = useCart();

  const scrollToBottom = () => {
    const el = messagesContainerRef.current;
    if (el) el.scrollTop = el.scrollHeight;
  };
  const scrollToTop = () => {
    const el = messagesContainerRef.current;
    if (el) el.scrollTop = 0;
  };
  const handleMessagesScroll = () => {
    const el = messagesContainerRef.current;
    if (!el) return;
    // Nếu người dùng cuộn lên đọc tin nhắn cũ thì ngừng tự động kéo xuống cuối
    autoScrollRef.current = (el.scrollHeight - el.scrollTop - el.clientHeight) < 120;
  };

  useEffect(() => {
    if (isOpen && autoScrollRef.current) scrollToBottom();
  }, [messages, loading, isOpen]);

  // Khi vừa mở widget: đứng ở đầu để xem tin nhắn chào / nội dung trước đó
  useEffect(() => {
    if (isOpen) requestAnimationFrame(scrollToTop);
  }, [isOpen]);

  // Listen to custom 'open-ai-chat' event from Hero/Banner & Esc key to close overlays
  useEffect(() => {
    const handleOpenChat = () => setIsOpen(true);
    const handleKeyDown = (e) => {
      if (e.key === 'Escape' && isOpen) {
        if (appointmentModalOpen) setAppointmentModalOpen(false);
        else if (showHistory) setShowHistory(false);
        else setIsOpen(false);
      }
    };
    window.addEventListener('open-ai-chat', handleOpenChat);
    window.addEventListener('keydown', handleKeyDown);
    return () => {
      window.removeEventListener('open-ai-chat', handleOpenChat);
      window.removeEventListener('keydown', handleKeyDown);
    };
  }, [isOpen, appointmentModalOpen, showHistory]);

  // Tải danh sách phiên khi mở widget (chỉ user đăng nhập)
  useEffect(() => {
    if (!isOpen || !user) return;
    api.get('/chat/sessions').then((res) => {
      if (res.success && res.data) setSessions(res.data);
    }).catch(() => {});
  }, [isOpen, user]);

  const openHistory = () => {
    setShowHistory(true);
    if (user) api.get('/chat/sessions').then((res) => {
      if (res.success && res.data) setSessions(res.data);
    }).catch(() => {});
  };

  const handleOpenSession = async (sid) => {
    setLoadingHistory(true);
    try {
      const res = await api.get(`/chat/history/${sid}`);
      if (res.success && res.data) {
        const parsed = (res.data.messages || []).map((m) => {
          let products = [];
          try { products = m.productMetadata ? JSON.parse(m.productMetadata) : []; } catch { products = []; }
          return {
            id: m.id || `${sid}-${m.createdAt}`,
            sender: (m.sender || 'ASSISTANT').toUpperCase() === 'USER' ? 'USER' : 'ASSISTANT',
            content: m.content,
            suggestedProducts: Array.isArray(products) ? products : [],
          };
        });
        setMessages(parsed.length ? parsed : [{ id: 'empty-session', sender: 'ASSISTANT', content: 'Phiên này chưa có tin nhắn.', suggestedProducts: [] }]);
        setSessionId(sid);
        localStorage.setItem('phuquy_chat_session', sid);
        setShowHistory(false);
        autoScrollRef.current = false;
        requestAnimationFrame(scrollToTop);
      }
    } catch (err) {
      toast.error(err.message || 'Không tải được lịch sử phiên')
    } finally {
      setLoadingHistory(false);
    }
  };

  // Set default appointment form when user changes
  useEffect(() => {
    if (user) {
      setAppointForm((prev) => ({
        ...prev,
        customerName: user.fullName || '',
        phone: user.phone || '',
      }));
    }
  }, [user]);

  // Setup Web Speech API for Voice Input
  useEffect(() => {
    const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
    if (SpeechRecognition) {
      const recognition = new SpeechRecognition();
      recognition.continuous = false;
      recognition.interimResults = false;
      recognition.lang = 'vi-VN';

      recognition.onresult = (event) => {
        const transcript = event.results[0][0].transcript;
        if (transcript) {
          setInputMessage((prev) => (prev ? prev + ' ' + transcript : transcript));
        }
        setIsListening(false);
      };

      recognition.onerror = (event) => {
        console.warn('Speech recognition error:', event.error);
        setIsListening(false);
      };

      recognition.onend = () => {
        setIsListening(false);
      };

      recognitionRef.current = recognition;
    }
  }, []);

  const toggleVoiceInput = () => {
    if (!recognitionRef.current) {
      toast.error('Trình duyệt của bạn không hỗ trợ tính năng nhận diện giọng nói. Vui lòng thử Google Chrome hoặc Edge.')
      return;
    }

    if (isListening) {
      recognitionRef.current.stop();
      setIsListening(false);
    } else {
      try {
        recognitionRef.current.start();
        setIsListening(true);
      } catch (err) {
        console.error('Failed to start speech recognition:', err);
      }
    }
  };

  const speakMessage = (text) => {
    if (!window.speechSynthesis || !text) return;
    window.speechSynthesis.cancel();
    const cleanText = text.replace(/[*_`#>-]/g, ' ').replace(/\s+/g, ' ').trim();
    const utterance = new SpeechSynthesisUtterance(cleanText);
    utterance.lang = 'vi-VN';
    utterance.rate = 1.02;
    window.speechSynthesis.speak(utterance);
  };

  // Welcome message
  useEffect(() => {
    if (messages.length === 0) {
      setMessages([
        {
          id: 'welcome',
          sender: 'ASSISTANT',
          content: 'Xin chào quý khách! Tôi là **Phú Quý AI** - Trợ lý tư vấn chuyên sâu về nội thất.\n\nTôi có thể giúp bạn tìm kiếm sofa, bàn ăn, giường ngủ, tủ kệ theo kích thước, chất liệu hoặc ngân sách dựa trên kho dữ liệu thực tế của showroom. Bạn có thể gõ phím hoặc **bấm nút Micro 🎙️ để nói trực tiếp** nhé!',
          suggestedProducts: [],
        },
      ]);
    }
  }, []);

  const handleImageSelect = (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = () => {
      setSelectedImage(reader.result);
      setImagePreview(reader.result);
    };
    reader.readAsDataURL(file);
  };

  // Streaming Message Handler via SSE & Multimodal Vision
  const handleSendMessage = async (textToSend) => {
    const query = (textToSend || inputMessage).trim();
    if ((!query && !selectedImage) || loading) return;

    const currentImg = selectedImage;
    const currentPreview = imagePreview;
    setSelectedImage(null);
    setImagePreview(null);

    // Add user message
    const userMsg = {
      id: Date.now(),
      sender: 'USER',
      content: query || 'Tư vấn phong cách nội thất cho bức ảnh căn phòng này',
      image: currentPreview,
    };

    // Placeholder for assistant stream message
    const botMsgId = Date.now() + 1;
    const initialBotMsg = {
      id: botMsgId,
      sender: 'ASSISTANT',
      content: currentImg ? '📸 Đang phân tích màu sắc, ánh sáng và phong cách căn phòng của bạn...' : '',
      suggestedProducts: [],
    };

    setMessages((prev) => [...prev, userMsg, initialBotMsg]);
    setInputMessage('');
    setLoading(true);
    autoScrollRef.current = true;
    requestAnimationFrame(scrollToBottom);

    // Nếu có hình ảnh, gọi API Multimodal Vision
    if (currentImg) {
      try {
        const res = await api.post('/chat/message', {
          sessionId: sessionId,
          message: query || 'Hãy phân tích hình ảnh phòng khách này và tư vấn đồ nội thất phù hợp từ showroom Phú Quý',
          imageBase64: currentImg,
        });

        if (res.data) {
          if (res.data.sessionId && res.data.sessionId !== sessionId) {
            setSessionId(res.data.sessionId);
            localStorage.setItem('phuquy_chat_session', res.data.sessionId);
          }
          setMessages((prev) =>
            prev.map((msg) =>
              msg.id === botMsgId
                ? {
                    ...msg,
                    content: res.data.reply,
                    suggestedProducts: res.data.suggestedProducts || [],
                  }
                : msg
            )
          );
        }
      } catch (err) {
        setMessages((prev) =>
          prev.map((msg) =>
            msg.id === botMsgId ? { ...msg, content: 'Đã xảy ra lỗi khi phân tích ảnh: ' + err.message } : msg
          )
        );
      } finally {
        setLoading(false);
      }
      return;
    }

    try {
      const token = localStorage.getItem('phuquy_token');
      const response = await fetch('/api/v1/chat/stream', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          ...(token ? { Authorization: `Bearer ${token}` } : {}),
        },
        body: JSON.stringify({
          sessionId: sessionId,
          message: query,
        }),
      });

      if (!response.ok) {
        throw new Error('Streaming connection failed');
      }

      const reader = response.body.getReader();
      const decoder = new TextDecoder('utf-8');
      let buffer = '';
      let currentEvent = 'message';

      while (true) {
        const { value, done } = await reader.read();
        if (done) break;

        buffer += decoder.decode(value, { stream: true });
        const lines = buffer.split(/\r?\n/);
        buffer = lines.pop() || '';

        for (const line of lines) {
          if (line.trim() === '') {
            currentEvent = 'message';
            continue;
          }
          if (line.startsWith('event:')) {
            currentEvent = line.replace('event:', '').trim();
          } else if (line.startsWith('data:')) {
            // CHỈ bỏ 1 khoảng trắng ngay sau "data:" - KHÔNG dùng trim() vì
            // token khoảng trắng là nội dung hợp lệ, trim() sẽ xóa mất.
            const rawData = line.slice(5).replace(/^ /, '');
            const dataStr = rawData.trim();

            if (currentEvent === 'meta') {
              try {
                const meta = JSON.parse(dataStr);
                if (meta.sessionId && meta.sessionId !== sessionId) {
                  setSessionId(meta.sessionId);
                  localStorage.setItem('phuquy_chat_session', meta.sessionId);
                }
                const suggested = meta.products || meta.suggestedProducts;
                if (suggested) {
                  setMessages((prev) =>
                    prev.map((msg) =>
                      msg.id === botMsgId ? { ...msg, suggestedProducts: suggested } : msg
                    )
                  );
                }
              } catch (e) {
                console.error('Error parsing SSE meta:', e);
              }
            } else if (currentEvent === 'token') {
              // Token được backend gửi dưới dạng JSON string để giữ nguyên
              // khoảng trắng và ký tự markdown. Fallback về raw nếu không parse được.
              let token = rawData;
              try {
                const parsed = JSON.parse(rawData);
                if (typeof parsed === 'string') token = parsed;
              } catch (e) {
                token = rawData;
              }
              setMessages((prev) =>
                prev.map((msg) =>
                  msg.id === botMsgId ? { ...msg, content: msg.content + token } : msg
                )
              );
            } else if (currentEvent === 'done' || dataStr === '[DONE]') {
              setLoading(false);
            }
          }
        }
      }
    } catch (err) {
      console.warn('Falling back to standard message API:', err);
      try {
        const res = await api.post('/chat/message', {
          sessionId: sessionId,
          message: query,
        });
        if (res.success && res.data) {
          setMessages((prev) =>
            prev.map((msg) =>
              msg.id === botMsgId
                ? {
                    ...msg,
                    content: res.data.reply,
                    suggestedProducts: res.data.suggestedProducts || [],
                  }
                : msg
            )
          );
        }
      } catch (fallbackErr) {
        setMessages((prev) =>
          prev.map((msg) =>
            msg.id === botMsgId
              ? {
                  ...msg,
                  content: 'Xin lỗi bạn, dịch vụ tư vấn AI đang bảo trì kết nối. Bạn vui lòng thử lại sau giây lát!',
                }
              : msg
          )
        );
      }
    } finally {
      setLoading(false);
    }
  };

  const resetChat = () => {
    localStorage.removeItem('phuquy_chat_session');
    setSessionId(null);
    autoScrollRef.current = false;
    setMessages([
      {
        id: 'welcome-new',
        sender: 'ASSISTANT',
        content: 'Chào bạn! Phiên trò chuyện mới đã bắt đầu. Hãy cho Phú Quý biết yêu cầu nội thất của bạn nhé!',
        suggestedProducts: [],
      },
    ]);
  };

  const handleQuickAdd = async (productId) => {
    if (!user) {
      toast.error('Vui lòng đăng nhập để thêm sản phẩm vào giỏ hàng')
      return;
    }
    try {
      await addToCart(productId, 1);
      toast.success('Đã thêm sản phẩm vào giỏ hàng thành công!')
    } catch (err) {
      toast.error(err.message)
    }
  };

  // Submit Showroom Appointment
  const handleAppointmentSubmit = async (e) => {
    e.preventDefault();
    if (!appointForm.customerName || !appointForm.phone || !appointForm.appointmentDate) {
      toast.error('Vui lòng điền đầy đủ họ tên, số điện thoại và ngày hẹn')
      return;
    }
    try {
      await api.post('/appointments', appointForm);
      setAppointSuccess(true);
      setTimeout(() => {
        setAppointSuccess(false);
        setAppointmentModalOpen(false);
        // Append confirmation card into chat
        setMessages((prev) => [
          ...prev,
          {
            id: Date.now(),
            sender: 'ASSISTANT',
            content: `🎉 **ĐẶT HẸN SHOWROOM THÀNH CÔNG!**\n\nCảm ơn **${appointForm.customerName}**! Showroom Nội thất Phú Quý (88 Xa Lộ Hà Nội, TP. Thủ Đức) đã ghi nhận lịch hẹn trải nghiệm của bạn vào ngày **${appointForm.appointmentDate} (${appointForm.appointmentTime})**.\n\nChuyên viên tư vấn sẽ chuẩn bị đón tiếp chu đáo nhất!`,
            suggestedProducts: [],
          },
        ]);
      }, 1500);
    } catch (err) {
      toast.error(err.message)
    }
  };

  return (
    <>
      {/* Floating Button */}
      {!isOpen && (
        <div className="fixed bottom-5 right-5 z-50 flex items-center gap-2.5">
          <button
            type="button"
            onClick={() => setIsOpen(true)}
            className="hidden sm:flex items-center gap-2 bg-white/95 backdrop-blur px-3.5 py-2 rounded-full shadow-lg text-xs font-semibold text-stone-700 hover:text-brand-700 transition"
          >
            <Sparkles className="w-3.5 h-3.5 text-brand-600" />
            <span>Tư vấn AI trực tuyến</span>
          </button>
          <button
            type="button"
            onClick={() => setIsOpen(true)}
            aria-label="Mở chatbot tư vấn AI"
            className="ai-glow-btn w-14 h-14 rounded-full bg-gradient-to-tr from-brand-700 via-brand-600 to-amber-500 text-white flex items-center justify-center shadow-2xl hover:scale-105 active:scale-95 transition-all duration-200"
            title="Mở chatbot tư vấn AI"
          >
            <Bot className="w-7 h-7" />
          </button>
        </div>
      )}

      {/* Chat Drawer Window (fixed acts as containing block; do NOT add 'relative' which overrides 'fixed' in Tailwind) */}
      {isOpen && (
        <section
          aria-label="Trợ lý tư vấn Phú Quý AI"
          className="fixed bottom-3 right-3 sm:bottom-6 sm:right-6 z-50 w-[calc(100vw-1.5rem)] sm:w-[420px] h-[600px] max-h-[88dvh] bg-[#FAF8F5] rounded-3xl shadow-[0_24px_60px_rgba(15,23,42,0.24)] ring-1 ring-black/5 flex flex-col overflow-hidden animate-in fade-in zoom-in-95 duration-200"
        >
          {/* Header */}
          <div className="bg-gradient-to-r from-brand-950 via-stone-900 to-brand-900 text-white px-4 py-3.5 flex items-center justify-between gap-2 shrink-0">
            <div className="flex items-center gap-2.5 min-w-0">
              <div className="relative shrink-0">
                <div className="w-9 h-9 rounded-2xl bg-white/10 flex items-center justify-center text-amber-300">
                  <Bot className="w-5 h-5" />
                </div>
                <span className="absolute -bottom-0.5 -right-0.5 w-2.5 h-2.5 bg-emerald-400 rounded-full ring-2 ring-stone-900" />
              </div>
              <div className="min-w-0">
                <h4 className="font-bold text-sm tracking-wide flex items-center gap-1.5 whitespace-nowrap">
                  <span>Phú Quý AI</span>
                  <span className="text-[10px] bg-amber-400/20 text-amber-200 px-1.5 py-0.5 rounded-md font-medium">
                    RAG AI
                  </span>
                </h4>
                <p className="text-[11px] text-stone-300 truncate">Tư vấn nội thất 24/7</p>
              </div>
            </div>

            <div className="flex items-center gap-1 shrink-0">
              <button
                type="button"
                onClick={() => (showHistory ? setShowHistory(false) : openHistory())}
                className={`p-1.5 rounded-lg transition ${showHistory ? 'bg-white/20 text-white' : 'text-stone-300 hover:text-white hover:bg-white/10'}`}
                title="Lịch sử trò chuyện"
                aria-label="Lịch sử trò chuyện"
              >
                <History className="w-4 h-4" />
              </button>
              <button
                type="button"
                onClick={() => setAppointmentModalOpen(true)}
                className="px-2 py-1.5 text-amber-300 hover:text-amber-200 rounded-lg hover:bg-white/10 transition flex items-center gap-1 text-[11px] font-semibold whitespace-nowrap"
                title="Đặt lịch hẹn xem trực tiếp tại showroom"
              >
                <Calendar className="w-3.5 h-3.5" />
                <span className="hidden sm:inline">Đặt hẹn</span>
              </button>
              <button
                type="button"
                onClick={resetChat}
                className="p-1.5 text-stone-300 hover:text-white rounded-lg hover:bg-white/10 transition"
                title="Bắt đầu phiên mới"
                aria-label="Bắt đầu phiên mới"
              >
                <RefreshCw className="w-4 h-4" />
              </button>
              <button
                type="button"
                onClick={() => setIsOpen(false)}
                className="p-1.5 text-stone-300 hover:text-white rounded-lg hover:bg-white/10 transition"
                title="Đóng cửa sổ"
                aria-label="Đóng cửa sổ chat"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
          </div>

          {/* Body Container (relative anchor ONLY inside flex body so panels never overlap header) */}
          <div className="relative flex-1 min-h-0 flex flex-col">
            {/* Session History Drawer */}
            {showHistory && (
              <div className="absolute inset-0 z-20 bg-white flex flex-col">
                <div className="px-4 py-2.5 bg-stone-50 flex items-center justify-between">
                  <h4 className="text-xs font-bold text-stone-900">Lịch sử trò chuyện</h4>
                  <button
                    type="button"
                    onClick={() => setShowHistory(false)}
                    className="p-1 rounded-lg text-stone-500 hover:text-stone-800 hover:bg-stone-200/60"
                    aria-label="Quay lại"
                  >
                    <ChevronLeft className="w-4 h-4" />
                  </button>
                </div>
                <div className="flex-1 min-h-0 overflow-y-auto p-3 space-y-2">
                  {!user && <p className="text-xs text-stone-500 p-2">Đăng nhập để xem lại các phiên tư vấn đã lưu.</p>}
                  {user && sessions.length === 0 && <p className="text-xs text-stone-500 p-2">Chưa có phiên trò chuyện nào được lưu.</p>}
                  {user && sessions.map((s) => (
                    <button
                      type="button"
                      key={s.sessionId}
                      onClick={() => handleOpenSession(s.sessionId)}
                      disabled={loadingHistory}
                      className={`w-full text-left p-3 rounded-2xl text-xs transition ${
                        s.sessionId === sessionId ? 'bg-brand-100/80 text-brand-950' : 'bg-stone-100/70 hover:bg-stone-100 text-stone-800'
                      }`}
                    >
                      <p className="font-bold truncate">{s.title || 'Cuộc trò chuyện tư vấn'}</p>
                      <p className="text-[10px] text-stone-500 mt-0.5">
                        {s.createdAt ? new Date(s.createdAt).toLocaleString('vi-VN') : ''}
                      </p>
                    </button>
                  ))}
                </div>
                <div className="p-3 bg-stone-50">
                  <button
                    type="button"
                    onClick={() => { resetChat(); setShowHistory(false); }}
                    className="w-full py-2.5 bg-brand-600 hover:bg-brand-700 text-white font-bold text-xs rounded-xl transition"
                  >
                    + Bắt đầu phiên mới
                  </button>
                </div>
              </div>
            )}

            <div
              ref={messagesContainerRef}
              onScroll={handleMessagesScroll}
              className="flex-1 min-h-0 overflow-y-auto p-4 space-y-3.5 text-xs sm:text-sm"
            >
              {messages.map((msg) => (
                <div
                  key={msg.id}
                  className={`flex flex-col ${msg.sender === 'USER' ? 'items-end' : 'items-start'}`}
                >
                  <div
                    className={`max-w-[88%] rounded-2xl px-4 py-3 ${
                      msg.sender === 'USER'
                        ? 'bg-brand-600 text-white rounded-tr-sm shadow-sm'
                        : 'bg-white text-stone-800 rounded-tl-sm shadow-[0_2px_10px_rgba(28,25,23,0.06)]'
                    }`}
                  >
                    {msg.image && (
                      <img
                        src={msg.image}
                        alt="Ảnh phòng khách"
                        className="w-48 h-36 object-cover rounded-xl mb-2 shadow-sm"
                      />
                    )}
                    {msg.content ? (
                      <div className="space-y-1">
                        <div className={msg.sender === 'USER' ? 'text-xs sm:text-sm leading-relaxed' : 'chat-markdown text-xs sm:text-[13px] leading-relaxed'}>
                          <ReactMarkdown>{msg.content}</ReactMarkdown>
                        </div>
                        {msg.sender === 'ASSISTANT' && (
                          <button
                            type="button"
                            onClick={() => speakMessage(msg.content)}
                            className="text-[10px] text-stone-400 hover:text-brand-600 flex items-center gap-1 pt-1 transition"
                            title="Nghe trợ lý ảo đọc phản hồi"
                          >
                            <Volume2 className="w-3 h-3" /> Nghe tư vấn
                          </button>
                        )}
                      </div>
                    ) : (
                      <div className="flex items-center gap-1.5 py-1 text-stone-400">
                        <div className="w-1.5 h-1.5 bg-brand-500 rounded-full animate-bounce" />
                        <div className="w-1.5 h-1.5 bg-brand-500 rounded-full animate-bounce delay-100" />
                        <div className="w-1.5 h-1.5 bg-brand-500 rounded-full animate-bounce delay-200" />
                      </div>
                    )}
                  </div>

                  {/* Suggested Products Cards (RAG) */}
                  {msg.suggestedProducts && msg.suggestedProducts.length > 0 && (
                    <div className="w-full mt-2 space-y-1.5">
                      <p className="text-[11px] font-bold text-brand-800 uppercase tracking-wider flex items-center gap-1 px-1">
                        <Sparkles className="w-3 h-3 text-amber-500" /> Sản phẩm gợi ý:
                      </p>
                      <div className="grid grid-cols-1 gap-2">
                        {msg.suggestedProducts.map((p) => (
                          <div
                            key={p.id}
                            className="bg-white p-2.5 rounded-2xl shadow-[0_2px_8px_rgba(28,25,23,0.06)] flex items-center gap-3 hover:shadow-md transition"
                          >
                            <img
                              src={p.thumbnail || FALLBACK_PRODUCT_IMAGE}
                              alt={p.name}
                              onError={handleProductImageError}
                              className="w-14 h-14 rounded-xl object-cover flex-shrink-0 bg-stone-100"
                            />
                            <div className="flex-1 min-w-0">
                              <h5 className="font-bold text-xs text-stone-900 truncate">{p.name}</h5>
                              <p className="text-[11px] text-stone-500 truncate">{p.material || p.dimensions}</p>
                              <div className="text-xs font-extrabold text-brand-700 mt-0.5">
                                {formatPrice(p.discountPrice || p.price)}
                              </div>
                            </div>
                            <div className="flex flex-col gap-1 flex-shrink-0">
                              <Link
                                to={`/products/${p.slug}`}
                                onClick={() => setIsOpen(false)}
                                className="p-1.5 bg-stone-100 hover:bg-stone-200 text-stone-700 rounded-lg transition text-center"
                                title="Xem chi tiết"
                              >
                                <ExternalLink className="w-3.5 h-3.5" />
                              </Link>
                              <button
                                type="button"
                                onClick={() => handleQuickAdd(p.id)}
                                className="p-1.5 bg-brand-50 hover:bg-brand-600 hover:text-white text-brand-700 rounded-lg transition text-center"
                                title="Thêm vào giỏ"
                              >
                                <ShoppingBag className="w-3.5 h-3.5" />
                              </button>
                            </div>
                          </div>
                        ))}
                      </div>
                    </div>
                  )}
                </div>
              ))}

            </div>

            {/* Quick suggestions */}
            <div className="px-3 py-2 bg-white/90 flex gap-1.5 overflow-x-auto no-scrollbar shrink-0">
              {SUGGESTIONS.map((item, idx) => (
                <button
                  type="button"
                  key={idx}
                  onClick={() => handleSendMessage(item)}
                  className="whitespace-nowrap text-[11px] bg-stone-100 hover:bg-brand-100/80 hover:text-brand-800 text-stone-600 px-3 py-1.5 rounded-full transition flex-shrink-0"
                >
                  {item}
                </button>
              ))}
            </div>

            {/* Voice status banner if listening */}
            {isListening && (
              <div className="px-4 py-1.5 bg-red-50 text-red-600 text-[11px] font-semibold flex items-center justify-between animate-pulse shrink-0">
                <span className="flex items-center gap-1.5">
                  <span className="w-2 h-2 bg-red-600 rounded-full animate-ping" />
                  Đang lắng nghe tiếng Việt...
                </span>
                <button type="button" onClick={toggleVoiceInput} className="text-red-800 font-bold underline">
                  Dừng
                </button>
              </div>
            )}

            {/* Image attachment preview */}
            {imagePreview && (
              <div className="px-3 py-2 bg-amber-50 flex items-center justify-between shrink-0">
                <div className="flex items-center gap-2">
                  <img
                    src={imagePreview}
                    alt="Ảnh đính kèm"
                    className="w-10 h-10 rounded-lg object-cover shadow-sm"
                  />
                  <div className="text-[11px] text-amber-900 leading-tight">
                    <p className="font-bold">Ảnh không gian phòng</p>
                    <p className="text-[10px] text-amber-700">AI sẽ phân tích bố cục & đề xuất nội thất</p>
                  </div>
                </div>
                <button
                  type="button"
                  onClick={() => {
                    setSelectedImage(null);
                    setImagePreview(null);
                  }}
                  className="w-6 h-6 rounded-full bg-amber-200/80 hover:bg-red-500 hover:text-white text-stone-700 flex items-center justify-center text-xs transition"
                  title="Hủy ảnh"
                >
                  ✕
                </button>
              </div>
            )}

            {/* Input Form with Vision, Voice & Send */}
            <form
              onSubmit={(e) => {
                e.preventDefault();
                handleSendMessage();
              }}
              className="p-2.5 bg-white flex items-center gap-1.5 shrink-0"
            >
              <input
                type="text"
                placeholder={imagePreview ? 'Hỏi thêm về ảnh hoặc bấm gửi...' : 'Nhập câu hỏi, tải ảnh hoặc nói...'}
                value={inputMessage}
                onChange={(e) => setInputMessage(e.target.value)}
                disabled={loading}
                className="flex-1 min-w-0 text-xs sm:text-sm px-4 py-2.5 bg-stone-100 rounded-full focus:outline-none focus:bg-white focus:ring-2 focus:ring-brand-500/30 transition"
              />

              <input
                type="file"
                ref={fileInputRef}
                accept="image/*"
                className="hidden"
                onChange={handleImageSelect}
              />

              <button
                type="button"
                onClick={() => fileInputRef.current?.click()}
                className="w-9 h-9 rounded-full bg-stone-100 hover:bg-amber-100 hover:text-amber-800 text-stone-600 flex items-center justify-center transition flex-shrink-0"
                title="Tải ảnh phòng để AI tư vấn"
                aria-label="Tải ảnh phòng"
              >
                <ImageIcon className="w-4 h-4" />
              </button>

              <button
                type="button"
                onClick={toggleVoiceInput}
                className={`w-9 h-9 rounded-full flex items-center justify-center transition flex-shrink-0 ${
                  isListening
                    ? 'bg-red-600 text-white shadow-lg animate-bounce'
                    : 'bg-stone-100 text-stone-600 hover:bg-brand-100 hover:text-brand-700'
                }`}
                title={isListening ? 'Đang nghe... Bấm để tắt' : 'Bấm để nói'}
                aria-label="Nhập bằng giọng nói"
              >
                {isListening ? <MicOff className="w-4 h-4" /> : <Mic className="w-4 h-4" />}
              </button>

              <button
                type="submit"
                disabled={loading || (!inputMessage.trim() && !imagePreview)}
                aria-label="Gửi tin nhắn"
                className="w-9 h-9 rounded-full bg-brand-600 hover:bg-brand-700 disabled:opacity-40 text-white flex items-center justify-center shadow transition flex-shrink-0"
              >
                <Send className="w-4 h-4" />
              </button>
            </form>

            {/* Appointment Booking Overlay Inside Body */}
            {appointmentModalOpen && (
              <div className="absolute inset-0 z-30 bg-black/50 backdrop-blur-xs flex items-center justify-center p-4 overflow-y-auto">
                <div className="bg-white rounded-2xl w-full p-5 space-y-3.5 shadow-2xl max-h-full overflow-y-auto">
                  <div className="flex items-center justify-between pb-2">
                    <h3 className="font-bold text-sm text-stone-900 font-serif flex items-center gap-1.5">
                      <Calendar className="w-4 h-4 text-brand-600" /> Đặt Hẹn Xem Showroom
                    </h3>
                    <button
                      type="button"
                      onClick={() => setAppointmentModalOpen(false)}
                      className="p-1 rounded-lg text-stone-400 hover:text-stone-700 hover:bg-stone-100"
                      aria-label="Đóng"
                    >
                      <X className="w-4 h-4" />
                    </button>
                  </div>

                  {appointSuccess ? (
                    <div className="text-center py-6 space-y-2">
                      <CheckCircle2 className="w-10 h-10 text-emerald-600 mx-auto" />
                      <h4 className="font-bold text-sm text-stone-900">Đặt Lịch Hẹn Thành Công!</h4>
                      <p className="text-xs text-stone-500">Chuyên viên Phú Quý sẽ gọi điện xác nhận trong 10 phút.</p>
                    </div>
                  ) : (
                    <form onSubmit={handleAppointmentSubmit} className="space-y-3 text-xs">
                      <div>
                        <label className="font-semibold text-stone-700 block mb-1">Họ và tên *</label>
                        <input
                          type="text"
                          required
                          value={appointForm.customerName}
                          onChange={(e) => setAppointForm({ ...appointForm, customerName: e.target.value })}
                          placeholder="Nguyễn Văn A"
                          className="w-full px-3 py-2 bg-stone-100 rounded-xl focus:outline-none focus:bg-white focus:ring-2 focus:ring-brand-500/30"
                        />
                      </div>

                      <div>
                        <label className="font-semibold text-stone-700 block mb-1">Số điện thoại *</label>
                        <input
                          type="tel"
                          required
                          value={appointForm.phone}
                          onChange={(e) => setAppointForm({ ...appointForm, phone: e.target.value })}
                          placeholder="0909..."
                          className="w-full px-3 py-2 bg-stone-100 rounded-xl focus:outline-none focus:bg-white focus:ring-2 focus:ring-brand-500/30"
                        />
                      </div>

                      <div className="grid grid-cols-2 gap-2">
                        <div>
                          <label className="font-semibold text-stone-700 block mb-1">Ngày hẹn *</label>
                          <input
                            type="date"
                            required
                            value={appointForm.appointmentDate}
                            onChange={(e) => setAppointForm({ ...appointForm, appointmentDate: e.target.value })}
                            className="w-full px-2.5 py-2 bg-stone-100 rounded-xl text-[11px] focus:outline-none focus:bg-white focus:ring-2 focus:ring-brand-500/30"
                          />
                        </div>
                        <div>
                          <label className="font-semibold text-stone-700 block mb-1">Khung giờ</label>
                          <select
                            value={appointForm.appointmentTime}
                            onChange={(e) => setAppointForm({ ...appointForm, appointmentTime: e.target.value })}
                            className="w-full px-2.5 py-2 bg-stone-100 rounded-xl text-[11px] focus:outline-none focus:bg-white focus:ring-2 focus:ring-brand-500/30"
                          >
                            <option value="Sáng (9h - 11h30)">Sáng (9h - 11h30)</option>
                            <option value="Chiều (14h - 17h)">Chiều (14h - 17h)</option>
                            <option value="Tối (18h - 20h)">Tối (18h - 20h)</option>
                          </select>
                        </div>
                      </div>

                      <div>
                        <label className="font-semibold text-stone-700 block mb-1">Ghi chú (Mẫu muốn xem)</label>
                        <input
                          type="text"
                          value={appointForm.note}
                          onChange={(e) => setAppointForm({ ...appointForm, note: e.target.value })}
                          placeholder="Ví dụ: Muốn xem mẫu sofa da bò Ý Florence"
                          className="w-full px-3 py-2 bg-stone-100 rounded-xl focus:outline-none focus:bg-white focus:ring-2 focus:ring-brand-500/30"
                        />
                      </div>

                      <div className="pt-2 flex justify-end gap-2">
                        <button
                          type="button"
                          onClick={() => setAppointmentModalOpen(false)}
                          className="px-3.5 py-2 rounded-xl bg-stone-100 hover:bg-stone-200 text-stone-700 font-bold"
                        >
                          Hủy
                        </button>
                        <button
                          type="submit"
                          className="px-4 py-2 rounded-xl bg-brand-600 hover:bg-brand-700 text-white font-bold shadow"
                        >
                          Xác Nhận Hẹn
                        </button>
                      </div>
                    </form>
                  )}
                </div>
              </div>
            )}
          </div>
        </section>
      )}
    </>
  );
};

export default ChatWidget;
