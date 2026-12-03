import * as React from 'react';
import { Slot } from '@radix-ui/react-slot';
import { cva, type VariantProps } from 'class-variance-authority';
import { cn } from '@/lib/utils/cn';

const badgeVariants = cva(
  'inline-flex items-center justify-center gap-1.5 rounded-full border px-2.5 py-0.5 text-[11px] leading-4 font-semibold whitespace-nowrap shrink-0 [&_svg]:size-3 [&_svg]:pointer-events-none transition-colors',
  {
    variants: {
      variant: {
        default: 'bg-primary text-primary-foreground border-transparent',
        secondary: 'bg-secondary text-secondary-foreground border-border',
        outline: 'text-foreground border-border bg-card',
        success: 'bg-success-soft text-success border-success-border',
        warning: 'bg-warning-soft text-warning border-warning-border',
        destructive: 'bg-destructive-soft text-destructive border-destructive-border',
        info: 'bg-info-soft text-info border-info-border',
      },
    },
    defaultVariants: {
      variant: 'default',
    },
  }
);

function Badge({
  className,
  variant,
  asChild = false,
  ...props
}: React.ComponentProps<'span'> & VariantProps<typeof badgeVariants> & { asChild?: boolean }) {
  const Comp = asChild ? Slot : 'span';
  return (
    <Comp
      data-slot="badge"
      className={cn(badgeVariants({ variant }), className)}
      {...props}
    />
  );
}

export { Badge, badgeVariants };
