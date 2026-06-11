'use client'

import { useState, useEffect, useRef } from 'react'
import {
  collection, query, orderBy, onSnapshot,
  addDoc, serverTimestamp, Timestamp, doc, setDoc,
} from 'firebase/firestore'
import { clientDb } from '@/lib/firebase/client'
import { MessageCircle, Send, User } from 'lucide-react'

interface Mother {
  id: string
  name: string
  phone?: string
  district?: string
  upazila?: string
}

interface Message {
  id: string
  sender_id: string
  receiver_id: string
  content: string
  created_at: Date
  is_read: boolean
}

interface Props {
  currentUserId: string
  currentUserName: string
  mothers: Mother[]
}

function convId(a: string, b: string) {
  return [a, b].sort().join('_')
}

export default function ChatInterface({ currentUserId, currentUserName, mothers }: Props) {
  const [selected, setSelected] = useState<Mother | null>(mothers[0] ?? null)
  const [messages, setMessages] = useState<Message[]>([])
  const [input, setInput] = useState('')
  const [sending, setSending] = useState(false)
  const bottomRef = useRef<HTMLDivElement>(null)

  useEffect(() => {
    if (!selected) return
    const cid = convId(currentUserId, selected.id)
    const q = query(
      collection(clientDb, 'conversations', cid, 'messages'),
      orderBy('created_at')
    )
    const unsub = onSnapshot(q, snap => {
      setMessages(
        snap.docs.map(d => {
          const data = d.data()
          return {
            id: d.id,
            sender_id: data.sender_id as string,
            receiver_id: data.receiver_id as string,
            content: data.content as string,
            is_read: data.is_read as boolean ?? false,
            created_at: data.created_at instanceof Timestamp
              ? data.created_at.toDate()
              : new Date(),
          }
        })
      )
      setTimeout(() => bottomRef.current?.scrollIntoView({ behavior: 'smooth' }), 50)
    })
    return () => unsub()
  }, [selected, currentUserId])

  const [sendError, setSendError] = useState<string | null>(null)

  const sendMessage = async () => {
    if (!input.trim() || !selected || sending) return
    setSending(true)
    setSendError(null)
    const text = input.trim()
    setInput('')
    try {
      const cid = convId(currentUserId, selected.id)
      // Upsert the parent conversation doc (with participants) so the chat is
      // discoverable from both sides — mirrors the Flutter app's send path.
      await setDoc(
        doc(clientDb, 'conversations', cid),
        {
          participants: [currentUserId, selected.id],
          last_message: text,
          last_sender_id: currentUserId,
          updated_at: serverTimestamp(),
        },
        { merge: true },
      )
      await addDoc(collection(clientDb, 'conversations', cid, 'messages'), {
        sender_id: currentUserId,
        receiver_id: selected.id,
        content: text,
        is_read: false,
        created_at: serverTimestamp(),
      })
    } catch (e) {
      console.error('sendMessage error:', e)
      setInput(text)
      setSendError('Message failed to send. Please try again.')
      setTimeout(() => setSendError(null), 4000)
    } finally {
      setSending(false)
    }
  }

  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault()
      sendMessage()
    }
  }

  const formatTime = (d: Date) =>
    d.toLocaleTimeString('en-BD', { hour: '2-digit', minute: '2-digit' })

  return (
    <div className="flex h-[calc(100vh-130px)] bg-white rounded-xl shadow border border-gray-200 overflow-hidden">

      {/* Sidebar — mother list */}
      <div className="w-72 border-r border-gray-100 flex flex-col">
        <div className="px-4 py-4 border-b border-gray-100">
          <h2 className="text-lg font-bold text-gray-800">Assigned Mothers</h2>
          <p className="text-xs text-gray-400 mt-0.5">{mothers.length} patient{mothers.length !== 1 ? 's' : ''}</p>
        </div>

        <div className="flex-1 overflow-y-auto">
          {mothers.length === 0 ? (
            <div className="flex flex-col items-center justify-center h-full text-center p-6">
              <User className="w-12 h-12 text-gray-200 mb-3" />
              <p className="text-sm text-gray-400">No mothers assigned yet.</p>
              <p className="text-xs text-gray-300 mt-1">Assignments are created when you are linked to an area.</p>
            </div>
          ) : (
            mothers.map(m => (
              <button
                key={m.id}
                onClick={() => setSelected(m)}
                className={`w-full text-left px-4 py-3 border-b border-gray-50 hover:bg-primary-50 transition-colors ${
                  selected?.id === m.id ? 'bg-primary-50 border-l-4 border-l-primary' : ''
                }`}
              >
                <div className="flex items-center gap-3">
                  <div className="w-10 h-10 rounded-full bg-primary-100 flex items-center justify-center flex-shrink-0">
                    <span className="text-primary font-bold text-sm">
                      {m.name.charAt(0).toUpperCase()}
                    </span>
                  </div>
                  <div className="min-w-0">
                    <div className="font-medium text-gray-800 text-sm truncate">{m.name}</div>
                    {m.district && (
                      <div className="text-xs text-gray-400 truncate">
                        {m.district}{m.upazila ? `, ${m.upazila}` : ''}
                      </div>
                    )}
                    {m.phone && <div className="text-xs text-gray-400">{m.phone}</div>}
                  </div>
                </div>
              </button>
            ))
          )}
        </div>
      </div>

      {/* Conversation panel */}
      {selected ? (
        <div className="flex-1 flex flex-col">
          {/* Header */}
          <div className="px-5 py-4 border-b border-gray-100 flex items-center gap-3 bg-gray-50">
            <div className="w-10 h-10 rounded-full bg-primary-100 flex items-center justify-center">
              <span className="text-primary font-bold">{selected.name.charAt(0).toUpperCase()}</span>
            </div>
            <div>
              <div className="font-semibold text-gray-800">{selected.name}</div>
              <div className="text-xs text-gray-400">
                {selected.district}{selected.upazila ? ` · ${selected.upazila}` : ''}
                {selected.phone ? ` · ${selected.phone}` : ''}
              </div>
            </div>
          </div>

          {/* Messages */}
          <div className="flex-1 overflow-y-auto px-5 py-4 space-y-3 bg-gray-50">
            {messages.length === 0 && (
              <div className="flex flex-col items-center justify-center h-full text-center">
                <MessageCircle className="w-12 h-12 text-gray-200 mb-3" />
                <p className="text-sm text-gray-400">No messages yet.</p>
                <p className="text-xs text-gray-300 mt-1">Send a message to start the conversation.</p>
              </div>
            )}
            {messages.map(msg => {
              const isMine = msg.sender_id === currentUserId
              return (
                <div key={msg.id} className={`flex ${isMine ? 'justify-end' : 'justify-start'}`}>
                  <div className={`max-w-[70%] px-4 py-2.5 rounded-2xl text-sm shadow-sm ${
                    isMine
                      ? 'bg-primary text-white rounded-tr-sm'
                      : 'bg-white text-gray-800 rounded-tl-sm border border-gray-100'
                  }`}>
                    <p className="leading-relaxed whitespace-pre-wrap break-words">{msg.content}</p>
                    <p className={`text-[10px] mt-1 ${isMine ? 'text-white/60 text-right' : 'text-gray-300'}`}>
                      {formatTime(msg.created_at)}
                    </p>
                  </div>
                </div>
              )
            })}
            <div ref={bottomRef} />
          </div>

          {/* Send error */}
          {sendError && (
            <div className="px-4 py-2 bg-red-50 border-t border-red-100 text-xs text-red-600">
              {sendError}
            </div>
          )}

          {/* Input */}
          <div className="px-4 py-3 border-t border-gray-100 bg-white flex items-end gap-3">
            <textarea
              value={input}
              onChange={e => setInput(e.target.value)}
              onKeyDown={handleKeyDown}
              placeholder="Type a message… (Enter to send)"
              rows={1}
              className="flex-1 resize-none border border-gray-200 rounded-xl px-4 py-2.5 text-sm focus:outline-none focus:ring-2 focus:ring-primary focus:border-transparent max-h-32 overflow-y-auto"
            />
            <button
              onClick={sendMessage}
              disabled={!input.trim() || sending}
              className="w-10 h-10 bg-primary rounded-xl flex items-center justify-center text-white hover:bg-primary-dark transition-colors disabled:opacity-40 disabled:cursor-not-allowed flex-shrink-0"
            >
              <Send className="w-4 h-4" />
            </button>
          </div>
        </div>
      ) : (
        <div className="flex-1 flex items-center justify-center text-center">
          <div>
            <MessageCircle className="w-16 h-16 text-gray-200 mx-auto mb-4" />
            <p className="text-gray-400 text-sm">Select a mother to start chatting</p>
          </div>
        </div>
      )}
    </div>
  )
}
