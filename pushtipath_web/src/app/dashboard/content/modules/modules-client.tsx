'use client'

import { useState, useTransition, useCallback } from 'react'
import {
  Plus, Pencil, Eye, EyeOff, X, Save, Loader2,
  ChevronDown, ChevronRight, Trash2, BookOpen,
  DatabaseZap, FileText, HelpCircle, GripVertical,
  Check, AlertCircle, ExternalLink, Clock, Hash,
} from 'lucide-react'
import {
  createModule, updateModule, toggleModuleActive,
  saveLesson, deleteLesson,
  type LessonPayload, type ContentSection, type Question,
} from '../actions'
import { seedContentData } from '../seed-action'

// ─── Types ────────────────────────────────────────────────────────────────────
type Module = {
  id: string; module_number: number; title: string; subtitle: string
  icon_name: string; icon_color: string; is_active: boolean
  sort_order: number; lessons: LessonPayload[]
}

const ICON_OPTIONS = [
  { value: 'pregnant_woman', label: '🤰 Pregnant Woman' },
  { value: 'child_care', label: '👶 Child Care' },
  { value: 'restaurant', label: '🍽️ Food / Nutrition' },
  { value: 'health_and_safety', label: '🛡️ Health & Safety' },
  { value: 'book', label: '📚 Book / Learning' },
  { value: 'school', label: '🏫 School' },
  { value: 'favorite', label: '❤️ Health / Heart' },
  { value: 'vaccines', label: '💉 Vaccines' },
]

const LESSON_TYPES = [
  { value: 'text', label: '📄 Text Lesson' },
  { value: 'video', label: '▶️ Video Lesson' },
  { value: 'quiz', label: '❓ Quiz Only' },
]

const BLANK_LESSON = (): LessonPayload => ({
  lesson_id: '', title: '', type: 'text', duration_min: 10,
  sort_order: 99, youtube_video_id: '',
  content_sections: [{ heading: '', body: '' }],
  questions: [],
})

const BLANK_QUESTION = (): Question => ({
  question: '', options: ['', '', '', ''], correct_index: 0,
  explanation: '', xp_reward: 10,
})

// ─── Main component ───────────────────────────────────────────────────────────
export default function ModulesCmsClient({ modules: initial }: { modules: Module[] }) {
  const [modules, setModules] = useState(initial)
  const [expandedId, setExpandedId] = useState<string | null>(null)
  const [showModuleForm, setShowModuleForm] = useState(false)
  const [editingModule, setEditingModule] = useState<Module | null>(null)
  const [lessonEditor, setLessonEditor] = useState<{ moduleId: string; lesson: LessonPayload; isNew: boolean } | null>(null)
  const [isPending, startTransition] = useTransition()
  const [toast, setToast] = useState<{ msg: string; ok: boolean } | null>(null)

  const showToast = (msg: string, ok = true) => {
    setToast({ msg, ok })
    setTimeout(() => setToast(null), 3500)
  }

  const handleSeed = () => {
    startTransition(async () => {
      const res = await seedContentData()
      if (res.error) { showToast(res.error, false); return }
      showToast(`Seeded ${(res as { recipes?: number }).recipes ?? 0} recipes + ${(res as { modules?: number }).modules ?? 0} modules`)
      window.location.reload()
    })
  }

  // Module CRUD
  const handleModuleSave = (data: Omit<Module, 'id' | 'lessons'>) => {
    startTransition(async () => {
      const res = editingModule
        ? await updateModule(editingModule.id, { ...data, is_active: editingModule.is_active })
        : await createModule(data)
      if (res.error) { showToast(res.error, false); return }
      showToast(editingModule ? 'Module updated' : 'Module created')
      setShowModuleForm(false); setEditingModule(null)
      window.location.reload()
    })
  }

  const handleToggleModule = (id: string, current: boolean) => {
    startTransition(async () => {
      await toggleModuleActive(id, !current)
      setModules(prev => prev.map(m => m.id === id ? { ...m, is_active: !current } : m))
    })
  }

  // Lesson CRUD
  const openNewLesson = (moduleId: string, existingCount: number) => {
    const l = BLANK_LESSON()
    l.sort_order = existingCount + 1
    setLessonEditor({ moduleId, lesson: l, isNew: true })
  }

  const openEditLesson = (moduleId: string, lesson: LessonPayload) => {
    setLessonEditor({ moduleId, lesson: { ...lesson, questions: lesson.questions ?? [] }, isNew: false })
  }

  const handleLessonSave = (lesson: LessonPayload) => {
    if (!lessonEditor) return
    startTransition(async () => {
      const res = await saveLesson(lessonEditor.moduleId, lesson, lessonEditor.isNew)
      if (res.error) { showToast(res.error, false); return }
      showToast('Lesson saved successfully')
      setLessonEditor(null)
      window.location.reload()
    })
  }

  const handleDeleteLesson = (moduleId: string, lessonId: string, title: string) => {
    if (!confirm(`Delete lesson "${title}"? This cannot be undone.`)) return
    startTransition(async () => {
      const res = await deleteLesson(moduleId, lessonId)
      if (res.error) { showToast(res.error, false); return }
      showToast('Lesson deleted')
      setModules(prev => prev.map(m => m.id === moduleId
        ? { ...m, lessons: m.lessons.filter(l => l.lesson_id !== lessonId) } : m))
    })
  }

  return (
    <div className="relative">
      {/* Toast */}
      {toast && (
        <div className={`fixed top-4 right-4 z-[200] flex items-center gap-2 px-4 py-3 rounded-xl shadow-lg text-white text-sm font-medium transition-all ${toast.ok ? 'bg-green-600' : 'bg-red-500'}`}>
          {toast.ok ? <Check className="w-4 h-4" /> : <AlertCircle className="w-4 h-4" />}
          {toast.msg}
        </div>
      )}

      {/* Toolbar */}
      <div className="flex items-center justify-between mb-5">
        <p className="text-sm text-gray-500">{modules.length} modules</p>
        <div className="flex gap-2">
          {modules.length === 0 && (
            <button onClick={handleSeed} disabled={isPending}
              className="flex items-center gap-2 px-4 py-2 bg-amber-500 text-white rounded-lg text-sm font-medium hover:bg-amber-600 disabled:opacity-60">
              {isPending ? <Loader2 className="w-4 h-4 animate-spin" /> : <DatabaseZap className="w-4 h-4" />}
              Load Sample Data
            </button>
          )}
          <button onClick={() => { setEditingModule(null); setShowModuleForm(true) }}
            className="flex items-center gap-2 px-4 py-2 bg-primary text-white rounded-lg text-sm font-medium hover:bg-primary/90">
            <Plus className="w-4 h-4" /> Add Module
          </button>
        </div>
      </div>

      {/* Module list */}
      <div className="space-y-3">
        {modules.length === 0 && (
          <div className="bg-white rounded-xl border-2 border-dashed border-gray-200 p-12 text-center">
            <BookOpen className="w-10 h-10 text-gray-300 mx-auto mb-3" />
            <p className="text-gray-400 font-medium">No modules yet</p>
            <p className="text-gray-300 text-sm mt-1">Click "Load Sample Data" to start with pre-built content, or "Add Module" to create from scratch.</p>
          </div>
        )}

        {modules.map(m => (
          <div key={m.id} className="bg-white rounded-xl border border-gray-200 overflow-hidden shadow-sm">
            {/* Module header */}
            <div className="flex items-center gap-3 px-5 py-4">
              <button onClick={() => setExpandedId(expandedId === m.id ? null : m.id)}
                className="text-gray-400 hover:text-gray-600 flex-shrink-0 p-1 rounded hover:bg-gray-100">
                {expandedId === m.id ? <ChevronDown className="w-5 h-5" /> : <ChevronRight className="w-5 h-5" />}
              </button>
              <div className="w-10 h-10 rounded-lg flex items-center justify-center flex-shrink-0 text-lg"
                style={{ background: m.icon_color + '22', color: m.icon_color }}>
                <BookOpen className="w-5 h-5" />
              </div>
              <div className="flex-1 min-w-0">
                <div className="flex items-center gap-2">
                  <span className="text-xs font-bold text-gray-400 bg-gray-100 px-2 py-0.5 rounded">#{m.module_number}</span>
                  <span className="font-semibold text-gray-800 truncate">{m.title}</span>
                </div>
                <p className="text-xs text-gray-400 truncate mt-0.5">{m.subtitle || 'No subtitle'}</p>
              </div>
              <span className="text-xs text-gray-400 bg-gray-50 px-2 py-1 rounded-full flex-shrink-0">
                {m.lessons?.length ?? 0} lessons
              </span>
              <button onClick={() => handleToggleModule(m.id, m.is_active)}
                className={`flex items-center gap-1.5 text-xs px-3 py-1.5 rounded-full font-medium transition-colors flex-shrink-0 ${m.is_active ? 'bg-green-50 text-green-700 hover:bg-green-100' : 'bg-gray-100 text-gray-400 hover:bg-gray-200'}`}>
                {m.is_active ? <Eye className="w-3 h-3" /> : <EyeOff className="w-3 h-3" />}
                {m.is_active ? 'Visible' : 'Hidden'}
              </button>
              <button onClick={() => { setEditingModule(m); setShowModuleForm(true) }}
                className="p-2 text-gray-400 hover:text-primary hover:bg-primary/5 rounded-lg transition-colors">
                <Pencil className="w-4 h-4" />
              </button>
            </div>

            {/* Lessons panel */}
            {expandedId === m.id && (
              <div className="border-t border-gray-100 bg-gray-50/50 px-5 py-4">
                <div className="flex items-center justify-between mb-3">
                  <p className="text-xs font-semibold text-gray-500 uppercase tracking-wider flex items-center gap-1.5">
                    <FileText className="w-3.5 h-3.5" /> Lessons
                  </p>
                  <button onClick={() => openNewLesson(m.id, m.lessons?.length ?? 0)}
                    className="flex items-center gap-1.5 text-xs text-primary font-semibold bg-primary/5 hover:bg-primary/10 px-3 py-1.5 rounded-lg transition-colors">
                    <Plus className="w-3.5 h-3.5" /> Add Lesson
                  </button>
                </div>

                {(m.lessons ?? []).length === 0 && (
                  <div className="text-center py-6 text-gray-300">
                    <FileText className="w-8 h-8 mx-auto mb-2" />
                    <p className="text-sm">No lessons yet. Click "Add Lesson" to create one.</p>
                  </div>
                )}

                <div className="space-y-2">
                  {(m.lessons ?? []).map(l => (
                    <div key={l.lesson_id}
                      className="flex items-center gap-3 bg-white border border-gray-100 rounded-xl px-4 py-3 hover:border-primary/20 transition-colors group">
                      <GripVertical className="w-4 h-4 text-gray-200 flex-shrink-0" />
                      <div className="w-9 h-9 rounded-lg bg-primary/10 flex items-center justify-center flex-shrink-0">
                        <span className="text-xs font-bold text-primary">{l.lesson_id}</span>
                      </div>
                      <div className="flex-1 min-w-0">
                        <p className="text-sm font-semibold text-gray-800 truncate">{l.title}</p>
                        <div className="flex items-center gap-3 mt-0.5">
                          <span className="text-xs text-gray-400 flex items-center gap-1">
                            <Clock className="w-3 h-3" />{l.duration_min} min
                          </span>
                          <span className="text-xs text-gray-400 capitalize">{l.type}</span>
                          <span className="text-xs text-gray-400 flex items-center gap-1">
                            <FileText className="w-3 h-3" />{l.content_sections?.length ?? 0} sections
                          </span>
                          <span className="text-xs text-gray-400 flex items-center gap-1">
                            <HelpCircle className="w-3 h-3" />{l.questions?.length ?? 0} questions
                          </span>
                        </div>
                      </div>
                      <div className="flex items-center gap-1 opacity-0 group-hover:opacity-100 transition-opacity">
                        <button onClick={() => openEditLesson(m.id, l)}
                          className="flex items-center gap-1.5 text-xs text-primary bg-primary/5 hover:bg-primary/10 px-3 py-1.5 rounded-lg font-medium transition-colors">
                          <Pencil className="w-3.5 h-3.5" /> Edit
                        </button>
                        <button onClick={() => handleDeleteLesson(m.id, l.lesson_id, l.title)}
                          className="p-1.5 text-gray-300 hover:text-red-500 hover:bg-red-50 rounded-lg transition-colors">
                          <Trash2 className="w-4 h-4" />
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

      {/* Module form modal */}
      {showModuleForm && (
        <ModuleFormModal
          module={editingModule}
          modulesCount={modules.length}
          onSave={handleModuleSave}
          onClose={() => { setShowModuleForm(false); setEditingModule(null) }}
          isPending={isPending}
        />
      )}

      {/* Lesson editor modal */}
      {lessonEditor && (
        <LessonEditorModal
          lesson={lessonEditor.lesson}
          isNew={lessonEditor.isNew}
          isPending={isPending}
          onSave={handleLessonSave}
          onClose={() => setLessonEditor(null)}
        />
      )}
    </div>
  )
}

// ─── Module form modal ────────────────────────────────────────────────────────
function ModuleFormModal({ module: m, modulesCount, onSave, onClose, isPending }: {
  module: Module | null; modulesCount: number
  onSave: (d: Omit<Module, 'id' | 'lessons'>) => void
  onClose: () => void; isPending: boolean
}) {
  const [form, setForm] = useState({
    module_number: m?.module_number ?? modulesCount + 1,
    title: m?.title ?? '',
    subtitle: m?.subtitle ?? '',
    icon_name: m?.icon_name ?? 'book',
    icon_color: m?.icon_color ?? '#16A34A',
    sort_order: m?.sort_order ?? modulesCount + 1,
    is_active: m?.is_active ?? true,
  })

  return (
    <Modal title={m ? 'Edit Module' : 'Add New Module'} onClose={onClose} wide={false}>
      <div className="space-y-4 p-5">
        <div className="grid grid-cols-2 gap-4">
          <Field label="Module Number" hint="e.g. 1, 2, 3">
            <input type="number" value={form.module_number} onChange={e => setForm(p => ({ ...p, module_number: +e.target.value }))}
              className={inputCls} />
          </Field>
          <Field label="Display Order" hint="Lower = shown first">
            <input type="number" value={form.sort_order} onChange={e => setForm(p => ({ ...p, sort_order: +e.target.value }))}
              className={inputCls} />
          </Field>
        </div>

        <Field label="Module Title (Bengali)" hint="e.g. গর্ভবতী নারীর পরিচর্যা" required>
          <input value={form.title} onChange={e => setForm(p => ({ ...p, title: e.target.value }))}
            placeholder="গর্ভবতী নারীর পরিচর্যা" className={inputCls} />
        </Field>

        <Field label="Subtitle" hint="Short description shown below the title">
          <input value={form.subtitle} onChange={e => setForm(p => ({ ...p, subtitle: e.target.value }))}
            placeholder="গর্ভাবস্থায় পুষ্টি, স্বাস্থ্য পরীক্ষা ও বিপদচিহ্ন" className={inputCls} />
        </Field>

        <div className="grid grid-cols-2 gap-4">
          <Field label="Icon" hint="Visual icon shown in the app">
            <select value={form.icon_name} onChange={e => setForm(p => ({ ...p, icon_name: e.target.value }))}
              className={inputCls}>
              {ICON_OPTIONS.map(o => <option key={o.value} value={o.value}>{o.label}</option>)}
            </select>
          </Field>
          <Field label="Icon Color" hint="Color of the module card">
            <div className="flex items-center gap-2">
              <input type="color" value={form.icon_color}
                onChange={e => setForm(p => ({ ...p, icon_color: e.target.value }))}
                className="w-12 h-10 rounded-lg border border-gray-200 cursor-pointer p-1" />
              <span className="text-sm text-gray-500">{form.icon_color}</span>
            </div>
          </Field>
        </div>

        {m && (
          <label className="flex items-center gap-2 cursor-pointer select-none">
            <input type="checkbox" checked={form.is_active}
              onChange={e => setForm(p => ({ ...p, is_active: e.target.checked }))}
              className="w-4 h-4 accent-green-600" />
            <span className="text-sm text-gray-700 font-medium">Show in app (active)</span>
          </label>
        )}

        <div className="flex justify-end gap-3 pt-2 border-t border-gray-100">
          <button onClick={onClose} className={cancelBtn}>Cancel</button>
          <button onClick={() => onSave(form)} disabled={!form.title || isPending} className={saveBtn}>
            {isPending ? <Loader2 className="w-4 h-4 animate-spin" /> : <Save className="w-4 h-4" />}
            {m ? 'Save Changes' : 'Create Module'}
          </button>
        </div>
      </div>
    </Modal>
  )
}

// ─── Lesson editor modal ──────────────────────────────────────────────────────
function LessonEditorModal({ lesson: initial, isNew, isPending, onSave, onClose }: {
  lesson: LessonPayload; isNew: boolean; isPending: boolean
  onSave: (l: LessonPayload) => void; onClose: () => void
}) {
  const [lesson, setLesson] = useState<LessonPayload>(initial)
  const [tab, setTab] = useState<'info' | 'sections' | 'questions'>('info')

  const updateField = useCallback(<K extends keyof LessonPayload>(k: K, v: LessonPayload[K]) =>
    setLesson(p => ({ ...p, [k]: v })), [])

  // Content sections
  const addSection = () => setLesson(p => ({
    ...p, content_sections: [...p.content_sections, { heading: '', body: '' }]
  }))
  const updateSection = (i: number, field: 'heading' | 'body', val: string) =>
    setLesson(p => ({
      ...p, content_sections: p.content_sections.map((s, idx) => idx === i ? { ...s, [field]: val } : s)
    }))
  const removeSection = (i: number) =>
    setLesson(p => ({ ...p, content_sections: p.content_sections.filter((_, idx) => idx !== i) }))

  // Questions
  const addQuestion = () => setLesson(p => ({ ...p, questions: [...p.questions, BLANK_QUESTION()] }))
  const updateQuestion = (i: number, patch: Partial<Question>) =>
    setLesson(p => ({ ...p, questions: p.questions.map((q, idx) => idx === i ? { ...q, ...patch } : q) }))
  const updateOption = (qi: number, oi: number, val: string) =>
    setLesson(p => ({
      ...p, questions: p.questions.map((q, idx) => {
        if (idx !== qi) return q
        const options = [...q.options] as [string, string, string, string]
        options[oi] = val
        return { ...q, options }
      })
    }))
  const removeQuestion = (i: number) =>
    setLesson(p => ({ ...p, questions: p.questions.filter((_, idx) => idx !== i) }))

  const TABS = [
    { id: 'info', label: '⚙️ Basic Info' },
    { id: 'sections', label: `📄 Content (${lesson.content_sections.length})` },
    { id: 'questions', label: `❓ Quiz (${lesson.questions.length})` },
  ] as const

  return (
    <Modal title={isNew ? 'Add New Lesson' : `Edit Lesson: ${lesson.lesson_id}`} onClose={onClose} wide>
      {/* Tab bar */}
      <div className="flex border-b border-gray-100 px-5 bg-gray-50/50">
        {TABS.map(t => (
          <button key={t.id} onClick={() => setTab(t.id as typeof tab)}
            className={`px-4 py-3 text-sm font-medium border-b-2 transition-colors ${tab === t.id ? 'border-primary text-primary' : 'border-transparent text-gray-500 hover:text-gray-700'}`}>
            {t.label}
          </button>
        ))}
      </div>

      <div className="p-5 overflow-y-auto max-h-[60vh]">

        {/* ── Basic Info tab ─────────────────────────────────────────────── */}
        {tab === 'info' && (
          <div className="space-y-4">
            <div className="bg-blue-50 text-blue-700 text-xs px-4 py-2.5 rounded-lg">
              Fill in the basic lesson details. The Lesson ID must be unique within this module (e.g. ১.১, ১.২).
            </div>
            <div className="grid grid-cols-2 gap-4">
              <Field label="Lesson ID" hint="Unique within this module, e.g. ১.১" required>
                <input value={lesson.lesson_id} onChange={e => updateField('lesson_id', e.target.value)}
                  placeholder="১.১" className={inputCls} disabled={!isNew} />
              </Field>
              <Field label="Sort Order" hint="Controls lesson sequence">
                <input type="number" value={lesson.sort_order} onChange={e => updateField('sort_order', +e.target.value)}
                  className={inputCls} />
              </Field>
            </div>
            <Field label="Lesson Title (Bengali)" hint="The title shown to the learner" required>
              <input value={lesson.title} onChange={e => updateField('title', e.target.value)}
                placeholder="গর্ভাবস্থায় পুষ্টি এবং জীবনযাপন" className={inputCls} />
            </Field>
            <div className="grid grid-cols-2 gap-4">
              <Field label="Lesson Type" hint="How the content is delivered">
                <select value={lesson.type} onChange={e => updateField('type', e.target.value)} className={inputCls}>
                  {LESSON_TYPES.map(t => <option key={t.value} value={t.value}>{t.label}</option>)}
                </select>
              </Field>
              <Field label="Duration (minutes)" hint="Estimated reading/viewing time">
                <input type="number" value={lesson.duration_min} onChange={e => updateField('duration_min', +e.target.value)}
                  className={inputCls} />
              </Field>
            </div>
            <Field label="YouTube Video ID" hint="The part after youtube.com/watch?v= — leave blank if no video">
              <div className="flex items-center gap-2">
                <ExternalLink className="w-4 h-4 text-red-500 flex-shrink-0" />
                <input value={lesson.youtube_video_id} onChange={e => updateField('youtube_video_id', e.target.value)}
                  placeholder="e.g. TLmgKnDwOSA" className={inputCls} />
              </div>
              {lesson.youtube_video_id && (
                <p className="text-xs text-gray-400 mt-1">
                  Preview: youtube.com/watch?v={lesson.youtube_video_id}
                </p>
              )}
            </Field>
          </div>
        )}

        {/* ── Content Sections tab ───────────────────────────────────────── */}
        {tab === 'sections' && (
          <div className="space-y-4">
            <div className="bg-green-50 text-green-700 text-xs px-4 py-2.5 rounded-lg">
              Content sections are the main body of the lesson. Each section has a heading (topic name) and a detailed body text.
            </div>

            {lesson.content_sections.length === 0 && (
              <div className="text-center py-8 text-gray-300 border-2 border-dashed border-gray-100 rounded-xl">
                <FileText className="w-8 h-8 mx-auto mb-2" />
                <p className="text-sm">No content sections yet. Add one below.</p>
              </div>
            )}

            {lesson.content_sections.map((s, i) => (
              <div key={i} className="border border-gray-200 rounded-xl overflow-hidden">
                <div className="bg-gray-50 px-4 py-2.5 flex items-center justify-between">
                  <span className="text-xs font-semibold text-gray-500 flex items-center gap-1.5">
                    <Hash className="w-3 h-3" /> Section {i + 1}
                  </span>
                  <button onClick={() => removeSection(i)}
                    className="p-1 text-gray-300 hover:text-red-500 rounded transition-colors">
                    <Trash2 className="w-3.5 h-3.5" />
                  </button>
                </div>
                <div className="p-4 space-y-3">
                  <Field label="Heading" hint="Topic name for this section">
                    <input value={s.heading} onChange={e => updateSection(i, 'heading', e.target.value)}
                      placeholder="e.g. পুষ্টি" className={inputCls} />
                  </Field>
                  <Field label="Body Text" hint="The detailed lesson content for this section">
                    <textarea value={s.body} onChange={e => updateSection(i, 'body', e.target.value)}
                      placeholder="Write the full lesson content here in Bengali..." rows={5}
                      className={`${inputCls} resize-none`} />
                  </Field>
                </div>
              </div>
            ))}

            <button onClick={addSection}
              className="w-full flex items-center justify-center gap-2 py-3 border-2 border-dashed border-primary/30 text-primary text-sm font-medium rounded-xl hover:bg-primary/5 transition-colors">
              <Plus className="w-4 h-4" /> Add Content Section
            </button>
          </div>
        )}

        {/* ── Questions tab ──────────────────────────────────────────────── */}
        {tab === 'questions' && (
          <div className="space-y-4">
            <div className="bg-purple-50 text-purple-700 text-xs px-4 py-2.5 rounded-lg">
              Quiz questions test the learner's understanding. Each question has 4 answer choices — mark one as correct. Learners earn XP for correct answers.
            </div>

            {lesson.questions.length === 0 && (
              <div className="text-center py-8 text-gray-300 border-2 border-dashed border-gray-100 rounded-xl">
                <HelpCircle className="w-8 h-8 mx-auto mb-2" />
                <p className="text-sm">No quiz questions yet. Add one below.</p>
              </div>
            )}

            {lesson.questions.map((q, qi) => (
              <QuestionEditor
                key={qi}
                q={q}
                index={qi}
                onUpdate={(patch) => updateQuestion(qi, patch)}
                onOptionChange={(oi, val) => updateOption(qi, oi, val)}
                onDelete={() => removeQuestion(qi)}
              />
            ))}

            <button onClick={addQuestion}
              className="w-full flex items-center justify-center gap-2 py-3 border-2 border-dashed border-purple-200 text-purple-600 text-sm font-medium rounded-xl hover:bg-purple-50 transition-colors">
              <Plus className="w-4 h-4" /> Add Quiz Question
            </button>
          </div>
        )}
      </div>

      {/* Footer */}
      <div className="flex items-center justify-between px-5 py-4 border-t border-gray-100 bg-gray-50/50">
        <div className="flex gap-2">
          {TABS.map(t => (
            <button key={t.id} onClick={() => setTab(t.id as typeof tab)}
              className={`text-xs px-3 py-1.5 rounded-lg font-medium transition-colors ${tab === t.id ? 'bg-primary/10 text-primary' : 'text-gray-400 hover:text-gray-600'}`}>
              {t.label}
            </button>
          ))}
        </div>
        <div className="flex gap-3">
          <button onClick={onClose} className={cancelBtn}>Cancel</button>
          <button onClick={() => onSave(lesson)} disabled={!lesson.lesson_id || !lesson.title || isPending}
            className={saveBtn}>
            {isPending ? <Loader2 className="w-4 h-4 animate-spin" /> : <Save className="w-4 h-4" />}
            Save Lesson
          </button>
        </div>
      </div>
    </Modal>
  )
}

// ─── Question editor ──────────────────────────────────────────────────────────
function QuestionEditor({ q, index, onUpdate, onOptionChange, onDelete }: {
  q: Question; index: number
  onUpdate: (p: Partial<Question>) => void
  onOptionChange: (oi: number, val: string) => void
  onDelete: () => void
}) {
  const LETTERS = ['A', 'B', 'C', 'D']

  return (
    <div className="border border-gray-200 rounded-xl overflow-hidden">
      <div className="bg-purple-50 px-4 py-2.5 flex items-center justify-between">
        <span className="text-xs font-semibold text-purple-600">Question {index + 1}</span>
        <button onClick={onDelete} className="p-1 text-purple-200 hover:text-red-500 rounded transition-colors">
          <Trash2 className="w-3.5 h-3.5" />
        </button>
      </div>
      <div className="p-4 space-y-4">
        <Field label="Question Text" required>
          <textarea value={q.question} onChange={e => onUpdate({ question: e.target.value })}
            placeholder="Write the question in Bengali..." rows={2}
            className={`${inputCls} resize-none`} />
        </Field>

        <div>
          <p className="text-xs font-semibold text-gray-500 mb-2">
            Answer Options — click the circle to mark the correct answer
          </p>
          <div className="space-y-2">
            {LETTERS.map((letter, oi) => (
              <div key={oi} className={`flex items-center gap-3 p-2.5 rounded-xl border-2 transition-colors ${q.correct_index === oi ? 'border-green-400 bg-green-50' : 'border-gray-100 hover:border-gray-200'}`}>
                <button
                  onClick={() => onUpdate({ correct_index: oi })}
                  className={`w-7 h-7 rounded-full border-2 flex items-center justify-center flex-shrink-0 text-xs font-bold transition-colors ${q.correct_index === oi ? 'bg-green-500 border-green-500 text-white' : 'border-gray-300 text-gray-400 hover:border-green-400'}`}>
                  {q.correct_index === oi ? <Check className="w-3.5 h-3.5" /> : letter}
                </button>
                <input value={q.options[oi]} onChange={e => onOptionChange(oi, e.target.value)}
                  placeholder={`Option ${letter}…`}
                  className="flex-1 text-sm bg-transparent border-none outline-none placeholder:text-gray-300" />
                {q.correct_index === oi && (
                  <span className="text-xs text-green-600 font-semibold flex-shrink-0">✓ Correct</span>
                )}
              </div>
            ))}
          </div>
        </div>

        <div className="grid grid-cols-2 gap-3">
          <Field label="Explanation" hint="Shown after the learner answers">
            <textarea value={q.explanation} onChange={e => onUpdate({ explanation: e.target.value })}
              placeholder="Why is this the correct answer?" rows={2}
              className={`${inputCls} resize-none text-sm`} />
          </Field>
          <Field label="XP Reward" hint="Points earned for correct answer">
            <input type="number" value={q.xp_reward} onChange={e => onUpdate({ xp_reward: +e.target.value })}
              min={0} max={100} className={inputCls} />
          </Field>
        </div>
      </div>
    </div>
  )
}

// ─── Shared primitives ────────────────────────────────────────────────────────
function Modal({ title, onClose, children, wide }: {
  title: string; onClose: () => void; children: React.ReactNode; wide?: boolean
}) {
  return (
    <div className="fixed inset-0 bg-black/40 z-50 flex items-center justify-center p-4">
      <div className={`bg-white rounded-2xl shadow-2xl flex flex-col ${wide ? 'w-full max-w-3xl' : 'w-full max-w-lg'} max-h-[90vh]`}>
        <div className="flex items-center justify-between px-5 py-4 border-b border-gray-100">
          <h2 className="font-bold text-gray-800 text-base">{title}</h2>
          <button onClick={onClose} className="p-1.5 text-gray-400 hover:text-gray-600 hover:bg-gray-100 rounded-lg transition-colors">
            <X className="w-4 h-4" />
          </button>
        </div>
        {children}
      </div>
    </div>
  )
}

function Field({ label, hint, required, children }: {
  label: string; hint?: string; required?: boolean; children: React.ReactNode
}) {
  return (
    <div>
      <label className="block text-xs font-semibold text-gray-600 mb-1">
        {label}{required && <span className="text-red-400 ml-0.5">*</span>}
        {hint && <span className="font-normal text-gray-400 ml-1">— {hint}</span>}
      </label>
      {children}
    </div>
  )
}

const inputCls = 'w-full text-sm border border-gray-200 rounded-lg px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary/30 focus:border-primary/50 bg-white placeholder:text-gray-300'
const saveBtn = 'flex items-center gap-2 px-4 py-2 bg-primary text-white rounded-lg text-sm font-semibold hover:bg-primary/90 disabled:opacity-50 disabled:cursor-not-allowed transition-colors'
const cancelBtn = 'px-4 py-2 text-sm text-gray-600 border border-gray-200 rounded-lg hover:bg-gray-50 transition-colors'
