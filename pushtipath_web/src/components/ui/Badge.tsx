import { HTMLAttributes, forwardRef } from 'react'
import { cn } from '@/lib/utils'

interface BadgeProps extends HTMLAttributes<HTMLSpanElement> {
  variant?: 'green' | 'yellow' | 'red' | 'primary' | 'gray'
  size?: 'sm' | 'md' | 'lg'
}

const Badge = forwardRef<HTMLSpanElement, BadgeProps>(
  ({ className, variant = 'primary', size = 'md', children, ...props }, ref) => {
    const variants = {
      green: 'risk-badge-green',
      yellow: 'risk-badge-yellow',
      red: 'risk-badge-red',
      primary: 'bg-primary-100 text-primary',
      gray: 'bg-gray-100 text-gray-700',
    }
    
    const sizes = {
      sm: 'text-xs px-2 py-0.5',
      md: 'text-sm px-3 py-1',
      lg: 'text-base px-4 py-1.5',
    }
    
    return (
      <span
        ref={ref}
        className={cn(
          'inline-flex items-center font-semibold rounded-[var(--radius-md)]',
          variants[variant],
          sizes[size],
          className
        )}
        {...props}
      >
        {children}
      </span>
    )
  }
)

Badge.displayName = 'Badge'

export default Badge

// Helper function to get badge variant from risk status
export function getRiskBadgeVariant(status?: string | null): 'green' | 'yellow' | 'red' {
  switch (status?.toLowerCase()) {
    case 'yellow':
    case 'moderate':
    case 'warning':
      return 'yellow'
    case 'red':
    case 'high':
    case 'critical':
    case 'severe':
      return 'red'
    default:
      return 'green'
  }
}
