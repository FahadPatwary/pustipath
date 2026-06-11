'use client'

import { useState, useTransition } from 'react'
import {
  Plus, Pencil, Eye, EyeOff, X, Save, Loader2,
  Trash2, ExternalLink, Clock, DollarSign, Check, AlertCircle, DatabaseZap,
} from 'lucide-react'
import { createRecipe, updateRecipe, toggleRecipeActive } from '../actions'
import { seedContentData } from '../seed-action'

// ─── Types ────────────────────────────────────────────────────────────────────
type Recipe = {
  id: string; title: string; emoji: string; hero_color: string
  cost: string; cook_time: string; tags: string[]; ingredients: string[]
  suitable_for: string[]; youtube_video_id: string; instructions: string
  is_active: boolean; sort_order: number
}

type RecipeForm = Omit<Recipe, 'id'>

const BLANK: RecipeForm = {
  title: '', emoji: '🍽️', hero_color: '#16A34A', cost: '', cook_time: '',
  tags: [], ingredients: [''], suitable_for: [], youtube_video_id: '',
  instructions: '', is_active: true, sort_order: 99,
}

const ALL_TAGS = ['প্রোটিন', 'নিরামিষ', 'উচ্চ প্রোটিন', 'ভিটামিন এ']

const RISK_OPTIONS = [
  { value: 'red', label: 'Severe (SAM)', color: 'bg-red-50 text-red-600 border-red-200' },
  { value: 'yellow', label: 'Moderate (MAM)', color: 'bg-yellow-50 text-yellow-700 border-yellow-200' },
  { value: 'green', label: 'Normal', color: 'bg-green-50 text-green-700 border-green-200' },
]

const EMOJI_PRESETS = ['🥘', '🍳', '🎃', '🍲', '🥬', '🍠', '🥗', '🫕', '🍱', '🥙', '🫓', '🥣']

// ─── Main component ───────────────────────────────────────────────────────────
export default function RecipesCmsClient({ recipes: initial }: { recipes: Recipe[] }) {
  const [recipes, setRecipes] = useState(initial)
  const [editingRecipe, setEditingRecipe] = useState<Recipe | null>(null)
  const [showForm, setShowForm] = useState(false)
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
      showToast('Sample data loaded!')
      window.location.reload()
    })
  }

  const handleSave = (form: RecipeForm) => {
    startTransition(async () => {
      const res = editingRecipe
        ? await updateRecipe(editingRecipe.id, form)
        : await createRecipe(form)
      if (res.error) { showToast(res.error, false); return }
      showToast(editingRecipe ? 'Recipe updated!' : 'Recipe created!')
      setShowForm(false); setEditingRecipe(null)
      window.location.reload()
    })
  }

  const handleToggle = (id: string, current: boolean) => {
    startTransition(async () => {
      await toggleRecipeActive(id, !current)
      setRecipes(prev => prev.map(r => r.id === id ? { ...r, is_active: !current } : r))
    })
  }

  return (
    <div className="relative">
      {toast && (
        <div className={`fixed top-4 right-4 z-[200] flex items-center gap-2 px-4 py-3 rounded-xl shadow-lg text-white text-sm font-medium ${toast.ok ? 'bg-green-600' : 'bg-red-500'}`}>
          {toast.ok ? <Check className="w-4 h-4" /> : <AlertCircle className="w-4 h-4" />}
          {toast.msg}
        </div>
      )}

      {/* Toolbar */}
      <div className="flex items-center justify-between mb-5">
        <p className="text-sm text-gray-500">{recipes.length} recipes</p>
        <div className="flex gap-2">
          {recipes.length === 0 && (
            <button onClick={handleSeed} disabled={isPending}
              className="flex items-center gap-2 px-4 py-2 bg-amber-500 text-white rounded-lg text-sm font-medium hover:bg-amber-600 disabled:opacity-60">
              {isPending ? <Loader2 className="w-4 h-4 animate-spin" /> : <DatabaseZap className="w-4 h-4" />}
              Load Sample Data
            </button>
          )}
          <button onClick={() => { setEditingRecipe(null); setShowForm(true) }}
            className="flex items-center gap-2 px-4 py-2 bg-primary text-white rounded-lg text-sm font-medium hover:bg-primary/90">
            <Plus className="w-4 h-4" /> Add Recipe
          </button>
        </div>
      </div>

      {/* Recipe grid */}
      {recipes.length === 0 ? (
        <div className="bg-white rounded-xl border-2 border-dashed border-gray-200 p-12 text-center">
          <p className="text-2xl mb-3">🥘</p>
          <p className="text-gray-400 font-medium">No recipes yet</p>
          <p className="text-gray-300 text-sm mt-1">Click "Load Sample Data" or "Add Recipe" to get started.</p>
        </div>
      ) : (
        <div className="bg-white rounded-xl border border-gray-200 overflow-hidden shadow-sm">
          <table className="w-full text-sm">
            <thead>
              <tr className="text-left text-[11px] text-gray-400 uppercase tracking-wide border-b border-gray-100 bg-gray-50">
                <th className="px-5 py-3">Recipe</th>
                <th className="px-4 py-3">Cost</th>
                <th className="px-4 py-3">Time</th>
                <th className="px-4 py-3">Suitable For</th>
                <th className="px-4 py-3">Status</th>
                <th className="px-4 py-3 text-right">Actions</th>
              </tr>
            </thead>
            <tbody className="divide-y divide-gray-50">
              {recipes.map(r => (
                <tr key={r.id} className="hover:bg-gray-50/50 transition-colors">
                  <td className="px-5 py-3.5">
                    <div className="flex items-center gap-3">
                      <div className="w-10 h-10 rounded-xl flex items-center justify-center text-xl flex-shrink-0 text-center leading-none"
                        style={{ background: r.hero_color + '20' }}>
                        {r.emoji}
                      </div>
                      <div>
                        <p className="font-semibold text-gray-800 text-sm">{r.title}</p>
                        <p className="text-xs text-gray-400 mt-0.5">
                          {r.tags.join(' · ') || 'No tags'}
                        </p>
                      </div>
                    </div>
                  </td>
                  <td className="px-4 py-3.5 text-gray-600 text-sm">{r.cost}</td>
                  <td className="px-4 py-3.5 text-gray-600 text-sm">{r.cook_time}</td>
                  <td className="px-4 py-3.5">
                    <div className="flex flex-wrap gap-1">
                      {r.suitable_for.map(s => {
                        const opt = RISK_OPTIONS.find(o => o.value === s)
                        return (
                          <span key={s} className={`text-[10px] px-2 py-0.5 rounded-full font-semibold border ${opt?.color ?? 'bg-gray-50 text-gray-500 border-gray-200'}`}>
                            {opt?.label ?? s}
                          </span>
                        )
                      })}
                    </div>
                  </td>
                  <td className="px-4 py-3.5">
                    <button onClick={() => handleToggle(r.id, r.is_active)}
                      className={`flex items-center gap-1.5 text-xs px-2.5 py-1.5 rounded-full font-semibold transition-colors border ${r.is_active ? 'bg-green-50 text-green-700 border-green-200 hover:bg-green-100' : 'bg-gray-50 text-gray-500 border-gray-200 hover:bg-gray-100'}`}>
                      {r.is_active ? <Eye className="w-3 h-3" /> : <EyeOff className="w-3 h-3" />}
                      {r.is_active ? 'Visible' : 'Hidden'}
                    </button>
                  </td>
                  <td className="px-4 py-3.5 text-right">
                    <button onClick={() => { setEditingRecipe(r); setShowForm(true) }}
                      className="inline-flex items-center gap-1.5 text-xs text-primary bg-primary/5 hover:bg-primary/10 px-3 py-1.5 rounded-lg font-medium transition-colors">
                      <Pencil className="w-3.5 h-3.5" /> Edit
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* Recipe form modal */}
      {showForm && (
        <RecipeFormModal
          recipe={editingRecipe}
          isPending={isPending}
          onSave={handleSave}
          onClose={() => { setShowForm(false); setEditingRecipe(null) }}
        />
      )}
    </div>
  )
}

// ─── Recipe form modal ────────────────────────────────────────────────────────
function RecipeFormModal({ recipe, isPending, onSave, onClose }: {
  recipe: Recipe | null; isPending: boolean
  onSave: (f: RecipeForm) => void; onClose: () => void
}) {
  const [form, setForm] = useState<RecipeForm>(
    recipe
      ? { ...recipe }
      : { ...BLANK, sort_order: 99 }
  )
  const [tab, setTab] = useState<'basic' | 'content' | 'settings'>('basic')

  const toggleTag = (tag: string) =>
    setForm(p => ({ ...p, tags: p.tags.includes(tag) ? p.tags.filter(t => t !== tag) : [...p.tags, tag] }))

  const toggleRisk = (val: string) =>
    setForm(p => ({ ...p, suitable_for: p.suitable_for.includes(val) ? p.suitable_for.filter(s => s !== val) : [...p.suitable_for, val] }))

  const updateIngredient = (i: number, val: string) =>
    setForm(p => ({ ...p, ingredients: p.ingredients.map((x, idx) => idx === i ? val : x) }))

  const addIngredient = () =>
    setForm(p => ({ ...p, ingredients: [...p.ingredients, ''] }))

  const removeIngredient = (i: number) =>
    setForm(p => ({ ...p, ingredients: p.ingredients.filter((_, idx) => idx !== i) }))

  const TABS = [
    { id: 'basic', label: '⚙️ Basic Info' },
    { id: 'content', label: '📝 Ingredients & Steps' },
    { id: 'settings', label: '🔧 Settings' },
  ] as const

  return (
    <div className="fixed inset-0 bg-black/40 z-50 flex items-center justify-center p-4">
      <div className="bg-white rounded-2xl shadow-2xl w-full max-w-2xl flex flex-col max-h-[90vh]">
        {/* Header */}
        <div className="flex items-center justify-between px-5 py-4 border-b border-gray-100">
          <div className="flex items-center gap-3">
            <div className="w-10 h-10 rounded-xl flex items-center justify-center text-2xl"
              style={{ background: form.hero_color + '22' }}>
              {form.emoji}
            </div>
            <div>
              <h2 className="font-bold text-gray-800">{recipe ? 'Edit Recipe' : 'Add New Recipe'}</h2>
              <p className="text-xs text-gray-400">{form.title || 'Untitled recipe'}</p>
            </div>
          </div>
          <button onClick={onClose} className="p-1.5 text-gray-400 hover:text-gray-600 hover:bg-gray-100 rounded-lg transition-colors">
            <X className="w-4 h-4" />
          </button>
        </div>

        {/* Tab bar */}
        <div className="flex border-b border-gray-100 px-5 bg-gray-50/50">
          {TABS.map(t => (
            <button key={t.id} onClick={() => setTab(t.id as typeof tab)}
              className={`px-4 py-3 text-sm font-medium border-b-2 transition-colors ${tab === t.id ? 'border-primary text-primary' : 'border-transparent text-gray-500 hover:text-gray-700'}`}>
              {t.label}
            </button>
          ))}
        </div>

        <div className="p-5 overflow-y-auto flex-1 space-y-4">

          {/* ── Basic Info ─────────────────────────────────────────────── */}
          {tab === 'basic' && (
            <>
              <Field label="Recipe Name (Bengali)" required>
                <input value={form.title} onChange={e => setForm(p => ({ ...p, title: e.target.value }))}
                  placeholder="e.g. মোরিঙ্গা ডাল খিচুড়ি" className={input} />
              </Field>

              <div>
                <Field label="Emoji Icon" hint="Pick one or type your own">
                  <div className="flex flex-wrap gap-2 mb-2">
                    {EMOJI_PRESETS.map(e => (
                      <button key={e} onClick={() => setForm(p => ({ ...p, emoji: e }))}
                        className={`w-10 h-10 text-xl rounded-lg border-2 transition-colors ${form.emoji === e ? 'border-primary bg-primary/5' : 'border-gray-100 hover:border-gray-200'}`}>
                        {e}
                      </button>
                    ))}
                  </div>
                  <input value={form.emoji} onChange={e => setForm(p => ({ ...p, emoji: e.target.value }))}
                    placeholder="Or type any emoji" className={`${input} text-xl`} />
                </Field>
              </div>

              <div className="grid grid-cols-2 gap-4">
                <Field label="Cost" hint="e.g. ৩৫ টাকা">
                  <div className="flex items-center gap-2">
                    <DollarSign className="w-4 h-4 text-green-500 flex-shrink-0" />
                    <input value={form.cost} onChange={e => setForm(p => ({ ...p, cost: e.target.value }))}
                      placeholder="৩৫ টাকা" className={input} />
                  </div>
                </Field>
                <Field label="Cook Time" hint="e.g. ২০ মিনিট">
                  <div className="flex items-center gap-2">
                    <Clock className="w-4 h-4 text-blue-500 flex-shrink-0" />
                    <input value={form.cook_time} onChange={e => setForm(p => ({ ...p, cook_time: e.target.value }))}
                      placeholder="২০ মিনিট" className={input} />
                  </div>
                </Field>
              </div>

              <Field label="Hero Color" hint="Main color theme for this recipe card">
                <div className="flex items-center gap-3">
                  <input type="color" value={form.hero_color}
                    onChange={e => setForm(p => ({ ...p, hero_color: e.target.value }))}
                    className="w-14 h-10 rounded-lg border border-gray-200 cursor-pointer p-1" />
                  <div className="flex gap-2 flex-wrap">
                    {['#2E7D32','#F59E0B','#E65100','#0277BD','#558B2F','#6A1B9A','#C62828','#00695C'].map(c => (
                      <button key={c} onClick={() => setForm(p => ({ ...p, hero_color: c }))}
                        className={`w-8 h-8 rounded-lg border-2 transition-all ${form.hero_color === c ? 'scale-110 border-gray-800' : 'border-transparent'}`}
                        style={{ background: c }} />
                    ))}
                  </div>
                </div>
              </Field>

              <Field label="YouTube Video ID" hint="The code after youtube.com/watch?v= — leave blank if no video">
                <div className="flex items-center gap-2">
                  <ExternalLink className="w-4 h-4 text-red-500 flex-shrink-0" />
                  <input value={form.youtube_video_id} onChange={e => setForm(p => ({ ...p, youtube_video_id: e.target.value }))}
                    placeholder="e.g. TLmgKnDwOSA" className={input} />
                </div>
              </Field>
            </>
          )}

          {/* ── Ingredients & Steps ──────────────────────────────────── */}
          {tab === 'content' && (
            <>
              <div>
                <Field label="Ingredients" hint="Add one ingredient per line" required>
                  <div className="space-y-2">
                    {form.ingredients.map((ing, i) => (
                      <div key={i} className="flex items-center gap-2">
                        <div className="w-6 h-6 rounded-full bg-primary/10 text-primary text-xs font-bold flex items-center justify-center flex-shrink-0">
                          {i + 1}
                        </div>
                        <input value={ing} onChange={e => updateIngredient(i, e.target.value)}
                          placeholder={`Ingredient ${i + 1}…`} className={input} />
                        {form.ingredients.length > 1 && (
                          <button onClick={() => removeIngredient(i)}
                            className="p-1.5 text-gray-300 hover:text-red-500 rounded-lg transition-colors flex-shrink-0">
                            <Trash2 className="w-3.5 h-3.5" />
                          </button>
                        )}
                      </div>
                    ))}
                  </div>
                </Field>
                <button onClick={addIngredient}
                  className="mt-2 flex items-center gap-1.5 text-sm text-primary font-medium hover:underline">
                  <Plus className="w-3.5 h-3.5" /> Add ingredient
                </button>
              </div>

              <Field label="Cooking Instructions" hint="Step-by-step instructions in Bengali">
                <textarea value={form.instructions} onChange={e => setForm(p => ({ ...p, instructions: e.target.value }))}
                  placeholder="চাল ও ডাল ভালো করে ধুয়ে নিন। তেলে হলুদ দিন। পানি দিয়ে ঢাকন দিয়ে রান্না করুন…"
                  rows={6} className={`${input} resize-none`} />
              </Field>
            </>
          )}

          {/* ── Settings ─────────────────────────────────────────────── */}
          {tab === 'settings' && (
            <>
              <Field label="Nutrition Tags" hint="Select all that apply">
                <div className="flex flex-wrap gap-2">
                  {ALL_TAGS.map(tag => (
                    <button key={tag} onClick={() => toggleTag(tag)}
                      className={`flex items-center gap-1.5 px-3 py-2 rounded-xl border-2 text-sm font-medium transition-all ${form.tags.includes(tag) ? 'border-primary bg-primary/5 text-primary' : 'border-gray-100 text-gray-500 hover:border-gray-200'}`}>
                      {form.tags.includes(tag) && <Check className="w-3.5 h-3.5" />}
                      {tag}
                    </button>
                  ))}
                </div>
              </Field>

              <Field label="Suitable For Which Children" hint="Select all risk groups this recipe is good for">
                <div className="space-y-2">
                  {RISK_OPTIONS.map(opt => (
                    <button key={opt.value} onClick={() => toggleRisk(opt.value)}
                      className={`w-full flex items-center gap-3 px-4 py-3 rounded-xl border-2 text-sm font-medium transition-all text-left ${form.suitable_for.includes(opt.value) ? `${opt.color} border-opacity-100` : 'border-gray-100 text-gray-500 hover:border-gray-200'}`}>
                      <div className={`w-5 h-5 rounded-full border-2 flex items-center justify-center flex-shrink-0 ${form.suitable_for.includes(opt.value) ? 'border-current bg-current' : 'border-gray-300'}`}>
                        {form.suitable_for.includes(opt.value) && <Check className="w-3 h-3 text-white" />}
                      </div>
                      {opt.label}
                    </button>
                  ))}
                </div>
              </Field>

              <div className="grid grid-cols-2 gap-4">
                <Field label="Display Order" hint="Lower number = shown first in app">
                  <input type="number" value={form.sort_order} onChange={e => setForm(p => ({ ...p, sort_order: +e.target.value }))}
                    className={input} />
                </Field>
                <Field label="Visibility">
                  <div className="flex items-center gap-3 pt-1">
                    <label className="flex items-center gap-2 cursor-pointer">
                      <input type="checkbox" checked={form.is_active}
                        onChange={e => setForm(p => ({ ...p, is_active: e.target.checked }))}
                        className="w-4 h-4 accent-green-600" />
                      <span className="text-sm text-gray-700 font-medium">Show in app</span>
                    </label>
                  </div>
                </Field>
              </div>
            </>
          )}
        </div>

        {/* Footer */}
        <div className="flex items-center justify-between px-5 py-4 border-t border-gray-100 bg-gray-50/50">
          <div className="flex gap-1">
            {TABS.map(t => (
              <button key={t.id} onClick={() => setTab(t.id as typeof tab)}
                className={`text-xs px-3 py-1.5 rounded-lg font-medium transition-colors ${tab === t.id ? 'bg-primary/10 text-primary' : 'text-gray-400 hover:text-gray-600'}`}>
                {t.label}
              </button>
            ))}
          </div>
          <div className="flex gap-3">
            <button onClick={onClose} className="px-4 py-2 text-sm text-gray-600 border border-gray-200 rounded-lg hover:bg-gray-50">
              Cancel
            </button>
            <button onClick={() => onSave(form)}
              disabled={!form.title || isPending}
              className="flex items-center gap-2 px-4 py-2 bg-primary text-white rounded-lg text-sm font-semibold hover:bg-primary/90 disabled:opacity-50 disabled:cursor-not-allowed">
              {isPending ? <Loader2 className="w-4 h-4 animate-spin" /> : <Save className="w-4 h-4" />}
              {recipe ? 'Save Changes' : 'Create Recipe'}
            </button>
          </div>
        </div>
      </div>
    </div>
  )
}

// ─── Shared primitives ─────────────────────────────────────────────────────────
function Field({ label, hint, required, children }: {
  label: string; hint?: string; required?: boolean; children: React.ReactNode
}) {
  return (
    <div>
      <label className="block text-xs font-semibold text-gray-600 mb-1.5">
        {label}{required && <span className="text-red-400 ml-0.5">*</span>}
        {hint && <span className="font-normal text-gray-400 ml-1.5">— {hint}</span>}
      </label>
      {children}
    </div>
  )
}

const input = 'w-full text-sm border border-gray-200 rounded-lg px-3 py-2 focus:outline-none focus:ring-2 focus:ring-primary/30 focus:border-primary/50 bg-white placeholder:text-gray-300'
