import { clsx, type ClassValue } from 'clsx'
import { twMerge } from 'tailwind-merge'
import { NutritionStatus } from './types'

export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}

export function nutritionStatusColor(status: NutritionStatus) {
  return {
    normal: 'text-green-600 bg-green-50',
    moderate: 'text-yellow-600 bg-yellow-50',
    severe: 'text-red-600 bg-red-50',
  }[status]
}

export function formatAge(months: number): string {
  if (months < 12) return `${months}m`
  const years = Math.floor(months / 12)
  const rem = months % 12
  return rem > 0 ? `${years}y ${rem}m` : `${years}y`
}

export function formatDate(iso: string): string {
  return new Date(iso).toLocaleDateString('en-BD', {
    day: '2-digit', month: 'short', year: 'numeric',
  })
}
