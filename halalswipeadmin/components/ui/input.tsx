import * as React from 'react';
import { cn } from '@/lib/utils/cn';

function Input({ className, type, ...props }: React.ComponentProps<'input'>) {
  return (
    <input
      type={type}
      data-slot="input"
      className={cn(
        'flex h-9 w-full min-w-0 rounded-md border border-input-border bg-input px-3 py-1 text-sm text-foreground',
        'placeholder:text-tertiary-foreground',
        'transition-[border-color,box-shadow,background-color] duration-150 ease-[var(--ease-out-craft)]',
        'focus-visible:outline-none focus-visible:bg-card focus-visible:border-primary focus-visible:ring-3 focus-visible:ring-ring',
        'disabled:pointer-events-none disabled:cursor-not-allowed disabled:opacity-50',
        className
      )}
      {...props}
    />
  );
}

export { Input };
