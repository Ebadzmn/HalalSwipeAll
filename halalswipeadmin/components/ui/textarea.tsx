import * as React from 'react';
import { cn } from '@/lib/utils/cn';

function Textarea({ className, ...props }: React.ComponentProps<'textarea'>) {
  return (
    <textarea
      data-slot="textarea"
      className={cn(
        'flex min-h-20 w-full rounded-md border border-input-border bg-input px-3 py-2 text-sm text-foreground',
        'placeholder:text-tertiary-foreground',
        'transition-[border-color,box-shadow,background-color] duration-150 ease-[var(--ease-out-craft)]',
        'focus-visible:outline-none focus-visible:bg-card focus-visible:border-primary focus-visible:ring-3 focus-visible:ring-ring',
        'disabled:cursor-not-allowed disabled:opacity-50',
        className
      )}
      {...props}
    />
  );
}

export { Textarea };
