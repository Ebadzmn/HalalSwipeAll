'use client';

import * as React from 'react';
import * as SwitchPrimitive from '@radix-ui/react-switch';
import { cn } from '@/lib/utils/cn';

function Switch({
  className,
  ...props
}: React.ComponentProps<typeof SwitchPrimitive.Root>) {
  return (
    <SwitchPrimitive.Root
      data-slot="switch"
      className={cn(
        'peer relative inline-flex h-5.5 w-10 shrink-0 cursor-pointer items-center rounded-full border border-input-border bg-input',
        'transition-colors duration-150 ease-[var(--ease-out-craft)]',
        'focus-visible:outline-none focus-visible:ring-3 focus-visible:ring-ring',
        'disabled:cursor-not-allowed disabled:opacity-50',
        'data-[state=checked]:bg-primary data-[state=checked]:border-primary',
        'after:content-[""] after:absolute after:-inset-y-2.5 after:-inset-x-1',
        className
      )}
      {...props}
    >
      <SwitchPrimitive.Thumb
        data-slot="switch-thumb"
        className={cn(
          'pointer-events-none block h-4 w-4 rounded-full bg-white shadow-xs',
          'transition-transform duration-150 ease-[var(--ease-out-craft)]',
          'translate-x-0.5 data-[state=checked]:translate-x-4.5'
        )}
      />
    </SwitchPrimitive.Root>
  );
}

export { Switch };
