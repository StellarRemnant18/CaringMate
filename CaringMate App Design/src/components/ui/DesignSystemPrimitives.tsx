import React from 'react';
import {
  AlertTriangle,
  ArrowLeft,
  Database,
  Inbox,
  RefreshCw,
  ShieldAlert,
} from 'lucide-react';

export const AppCard: React.FC<{
  children: React.ReactNode;
  className?: string;
  onClick?: () => void;
}> = ({ children, className = '', onClick }) => {
  const Comp = onClick ? 'button' : 'div';
  return (
    <Comp
      onClick={onClick}
      className={`w-full text-left rounded-2xl border border-slate-200/90 dark:border-slate-800 bg-white dark:bg-slate-900 p-4 shadow-[0_1px_2px_rgba(15,23,42,0.04)] transition-all ${
        onClick
          ? 'hover:border-teal-500/50 dark:hover:border-teal-500/40 active:scale-[0.99]'
          : ''
      } ${className}`}
    >
      {children}
    </Comp>
  );
};

export const SampleDataBadge: React.FC<{ label?: string }> = ({
  label = 'Sample Preview',
}) => (
  <span className="inline-flex items-center gap-1 rounded-full border border-teal-200 dark:border-teal-800/80 bg-teal-50 dark:bg-teal-950/60 px-2 py-0.5 text-[10px] font-semibold tracking-wide text-teal-800 dark:text-teal-300">
    <Database className="h-2.5 w-2.5" />
    {label}
  </span>
);

export const StatusPill: React.FC<{
  tone: 'teal' | 'emerald' | 'amber' | 'rose' | 'sky' | 'slate' | 'indigo';
  children: React.ReactNode;
}> = ({ tone, children }) => {
  const styles = {
    teal: 'bg-teal-50 text-teal-800 border-teal-200 dark:bg-teal-950/60 dark:text-teal-300 dark:border-teal-800',
    emerald:
      'bg-emerald-50 text-emerald-800 border-emerald-200 dark:bg-emerald-950/60 dark:text-emerald-300 dark:border-emerald-800',
    amber:
      'bg-amber-50 text-amber-800 border-amber-200 dark:bg-amber-950/60 dark:text-amber-300 dark:border-amber-800',
    rose: 'bg-rose-50 text-rose-800 border-rose-200 dark:bg-rose-950/60 dark:text-rose-300 dark:border-rose-800',
    sky: 'bg-sky-50 text-sky-800 border-sky-200 dark:bg-sky-950/60 dark:text-sky-300 dark:border-sky-800',
    slate:
      'bg-slate-100 text-slate-700 border-slate-200 dark:bg-slate-800 dark:text-slate-300 dark:border-slate-700',
    indigo:
      'bg-indigo-50 text-indigo-800 border-indigo-200 dark:bg-indigo-950/60 dark:text-indigo-300 dark:border-indigo-800',
  }[tone];

  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full border px-2.5 py-0.5 text-[11px] font-semibold ${styles}`}
    >
      {children}
    </span>
  );
};

export const SectionHeading: React.FC<{
  title: string;
  subtitle?: string;
  actionLabel?: string;
  onAction?: () => void;
}> = ({ title, subtitle, actionLabel, onAction }) => (
  <div className="flex items-end justify-between gap-2 mb-2.5">
    <div>
      <h2 className="text-[15px] font-bold tracking-tight text-slate-900 dark:text-slate-100">
        {title}
      </h2>
      {subtitle && (
        <p className="text-xs text-slate-500 dark:text-slate-400 mt-0.5">{subtitle}</p>
      )}
    </div>
    {actionLabel && onAction && (
      <button
        type="button"
        onClick={onAction}
        className="text-xs font-semibold text-teal-700 dark:text-teal-400 hover:underline py-0.5 px-1"
      >
        {actionLabel}
      </button>
    )}
  </div>
);

export const SubScreenHeader: React.FC<{
  title: string;
  subtitle?: string;
  onBack: () => void;
  rightSlot?: React.ReactNode;
}> = ({ title, subtitle, onBack, rightSlot }) => (
  <div className="sticky top-0 z-20 flex items-center justify-between gap-3 border-b border-slate-200/80 dark:border-slate-800 bg-white/95 dark:bg-slate-900/95 backdrop-blur-xs px-4 py-3">
    <div className="flex items-center gap-2.5 min-w-0">
      <button
        type="button"
        onClick={onBack}
        aria-label="Go back"
        className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800 text-slate-700 dark:text-slate-200 hover:bg-slate-100 dark:hover:bg-slate-700"
      >
        <ArrowLeft className="h-4 w-4" />
      </button>
      <div className="min-w-0">
        <h1 className="truncate text-[15px] font-bold text-slate-900 dark:text-white">
          {title}
        </h1>
        {subtitle && (
          <p className="truncate text-[11px] text-slate-500 dark:text-slate-400">
            {subtitle}
          </p>
        )}
      </div>
    </div>
    {rightSlot && <div className="shrink-0">{rightSlot}</div>}
  </div>
);

export const LoadingStateSkeleton: React.FC<{ label?: string }> = ({
  label = 'Loading module state...',
}) => (
  <div className="space-y-3 p-4" role="status" aria-label={label}>
    <div className="flex items-center gap-2 text-xs font-medium text-teal-700 dark:text-teal-400">
      <RefreshCw className="h-3.5 w-3.5 animate-spin" />
      <span>{label}</span>
    </div>
    <div className="h-24 rounded-2xl bg-slate-200/70 dark:bg-slate-800/80 animate-pulse" />
    <div className="grid grid-cols-2 gap-3">
      <div className="h-28 rounded-2xl bg-slate-200/70 dark:bg-slate-800/80 animate-pulse" />
      <div className="h-28 rounded-2xl bg-slate-200/70 dark:bg-slate-800/80 animate-pulse" />
    </div>
    <div className="h-32 rounded-2xl bg-slate-200/70 dark:bg-slate-800/80 animate-pulse" />
  </div>
);

export const EmptyStateCard: React.FC<{
  title: string;
  description: string;
  actionLabel?: string;
  onAction?: () => void;
}> = ({ title, description, actionLabel, onAction }) => (
  <div className="rounded-2xl border border-dashed border-slate-300 dark:border-slate-700 bg-white/70 dark:bg-slate-900/60 p-6 text-center">
    <div className="mx-auto mb-3 flex h-12 w-12 items-center justify-center rounded-2xl bg-slate-100 dark:bg-slate-800 text-slate-500 dark:text-slate-400">
      <Inbox className="h-6 w-6" />
    </div>
    <h3 className="text-sm font-bold text-slate-900 dark:text-white">{title}</h3>
    <p className="mt-1 text-xs leading-relaxed text-slate-500 dark:text-slate-400">
      {description}
    </p>
    {actionLabel && onAction && (
      <button
        type="button"
        onClick={onAction}
        className="mt-4 inline-flex items-center justify-center rounded-xl bg-teal-700 hover:bg-teal-800 dark:bg-teal-600 dark:hover:bg-teal-500 px-4 py-2.5 text-xs font-semibold text-white"
      >
        {actionLabel}
      </button>
    )}
  </div>
);

export const ErrorStateCard: React.FC<{
  title: string;
  description: string;
  onRetry?: () => void;
}> = ({ title, description, onRetry }) => (
  <div className="rounded-2xl border border-rose-200 dark:border-rose-900/70 bg-rose-50/70 dark:bg-rose-950/30 p-5 text-center">
    <div className="mx-auto mb-3 flex h-11 w-11 items-center justify-center rounded-2xl bg-rose-100 dark:bg-rose-900/50 text-rose-700 dark:text-rose-300">
      <AlertTriangle className="h-5 w-5" />
    </div>
    <h3 className="text-sm font-bold text-rose-950 dark:text-rose-200">{title}</h3>
    <p className="mt-1 text-xs leading-relaxed text-rose-800/90 dark:text-rose-300/80">
      {description}
    </p>
    {onRetry && (
      <button
        type="button"
        onClick={onRetry}
        className="mt-4 inline-flex items-center gap-1.5 rounded-xl bg-rose-700 hover:bg-rose-800 px-4 py-2 text-xs font-semibold text-white"
      >
        <RefreshCw className="h-3.5 w-3.5" />
        Retry
      </button>
    )}
  </div>
);

export const PermissionNoticeCard: React.FC<{
  title: string;
  description: string;
  actionLabel: string;
  onGrant: () => void;
}> = ({ title, description, actionLabel, onGrant }) => (
  <div className="rounded-2xl border border-amber-200 dark:border-amber-800/70 bg-amber-50/80 dark:bg-amber-950/30 p-4">
    <div className="flex items-start gap-3">
      <div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-amber-100 dark:bg-amber-900/60 text-amber-700 dark:text-amber-300">
        <ShieldAlert className="h-5 w-5" />
      </div>
      <div className="min-w-0 flex-1">
        <h3 className="text-sm font-bold text-amber-950 dark:text-amber-100">{title}</h3>
        <p className="mt-0.5 text-xs leading-relaxed text-amber-900/80 dark:text-amber-200/80">
          {description}
        </p>
        <button
          type="button"
          onClick={onGrant}
          className="mt-3 inline-flex items-center justify-center rounded-xl bg-amber-700 hover:bg-amber-800 dark:bg-amber-600 dark:hover:bg-amber-500 px-3.5 py-2 text-xs font-semibold text-white"
        >
          {actionLabel}
        </button>
      </div>
    </div>
  </div>
);
