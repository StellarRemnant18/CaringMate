import React from 'react';
import { Lock, Mail, ShieldCheck, UserCheck } from 'lucide-react';
import { CaringMateLogoMark } from '../brand/CaringMateLogo';
import { UserProfile } from '../../types/caringMate';

export const SplashScreenOverlay: React.FC<{
  onDismiss: () => void;
}> = ({ onDismiss }) => {
  return (
    <div className="absolute inset-0 z-50 flex flex-col items-center justify-between bg-teal-900 dark:bg-slate-950 px-6 py-10 text-white">
      <div className="flex w-full items-center justify-between text-[11px] font-medium text-teal-200/80">
        <span>Splash Concept · Flutter Launch</span>
        <span className="rounded-full border border-teal-700 bg-teal-800/70 px-2.5 py-0.5">
          CARELDER / CaringMate
        </span>
      </div>

      <div className="flex flex-col items-center text-center">
        <div className="rounded-3xl bg-white/10 p-3.5 ring-1 ring-white/20 shadow-lg">
          <CaringMateLogoMark size={76} variant="white" />
        </div>
        <h1 className="mt-5 text-2xl font-bold tracking-tight text-white">
          Caring<span className="text-teal-300">Mate</span>
        </h1>
        <p className="mt-1.5 max-w-[240px] text-xs leading-relaxed text-teal-100/85">
          Everyday personal health, medication care, hydration, movement, and emergency readiness.
        </p>

        <div className="mt-8 flex items-center gap-2 rounded-full bg-teal-950/60 px-3.5 py-1.5 text-[11px] text-teal-200 border border-teal-800">
          <span className="h-2 w-2 rounded-full bg-teal-400 animate-ping" />
          <span>Initializing Firebase & Android Health Connect...</span>
        </div>
      </div>

      <div className="w-full space-y-3">
        <button
          type="button"
          onClick={onDismiss}
          className="w-full rounded-xl bg-white py-3 text-sm font-bold text-teal-900 shadow-sm hover:bg-teal-50"
        >
          Enter Prototype Dashboard
        </button>
        <p className="text-center text-[10px] text-teal-200/70">
          Android Native Splash · Adaptive Icon &amp; Dark Theme Ready
        </p>
      </div>
    </div>
  );
};

export const AuthSignInPreviewScreen: React.FC<{
  onSignIn: (provider: UserProfile['authProvider']) => void;
}> = ({ onSignIn }) => {
  return (
    <div className="flex min-h-full flex-col justify-between bg-slate-50 dark:bg-slate-950 p-5">
      <div className="pt-4">
        <div className="flex items-center gap-3">
          <CaringMateLogoMark size={44} />
          <div>
            <h1 className="text-lg font-bold text-slate-900 dark:text-white">
              Welcome to CaringMate
            </h1>
            <p className="text-xs text-slate-500 dark:text-slate-400">
              Firebase Authentication · Existing Flutter Providers
            </p>
          </div>
        </div>

        <div className="mt-6 rounded-2xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 p-4 space-y-3">
          <div className="space-y-1.5">
            <label className="block text-xs font-semibold text-slate-700 dark:text-slate-300">
              Email address
            </label>
            <div className="flex items-center gap-2 rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800/70 px-3 py-2.5">
              <Mail className="h-4 w-4 text-slate-400" />
              <input
                type="email"
                defaultValue="aarav.mehta@example.com"
                className="w-full bg-transparent text-xs text-slate-900 dark:text-white focus:outline-none"
                aria-label="Email address"
              />
            </div>
          </div>
          <div className="space-y-1.5">
            <label className="block text-xs font-semibold text-slate-700 dark:text-slate-300">
              Password
            </label>
            <div className="flex items-center gap-2 rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800/70 px-3 py-2.5">
              <Lock className="h-4 w-4 text-slate-400" />
              <input
                type="password"
                defaultValue="••••••••••••"
                className="w-full bg-transparent text-xs text-slate-900 dark:text-white focus:outline-none"
                aria-label="Password"
              />
            </div>
          </div>
          <button
            type="button"
            onClick={() => onSignIn('Email')}
            className="w-full rounded-xl bg-teal-700 hover:bg-teal-800 dark:bg-teal-600 py-2.5 text-xs font-bold text-white"
          >
            Sign In with Email
          </button>
        </div>

        <div className="my-4 flex items-center gap-3">
          <div className="h-px flex-1 bg-slate-200 dark:bg-slate-800" />
          <span className="text-[11px] font-medium text-slate-400">or continue with</span>
          <div className="h-px flex-1 bg-slate-200 dark:bg-slate-800" />
        </div>

        <div className="space-y-2.5">
          <button
            type="button"
            onClick={() => onSignIn('Google')}
            className="flex w-full items-center justify-center gap-2 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 py-2.5 text-xs font-semibold text-slate-800 dark:text-slate-200 hover:bg-slate-50 dark:hover:bg-slate-800"
          >
            <span className="flex h-5 w-5 items-center justify-center rounded-full bg-slate-100 dark:bg-slate-800 text-[11px] font-bold text-teal-700 dark:text-teal-400">
              G
            </span>
            Continue with Google
          </button>
          <button
            type="button"
            onClick={() => onSignIn('GitHub')}
            className="flex w-full items-center justify-center gap-2 rounded-xl border border-slate-200 dark:border-slate-800 bg-white dark:bg-slate-900 py-2.5 text-xs font-semibold text-slate-800 dark:text-slate-200 hover:bg-slate-50 dark:hover:bg-slate-800"
          >
            <span className="flex h-5 w-5 items-center justify-center rounded-full bg-slate-900 dark:bg-slate-700 text-[10px] font-bold text-white">
              GH
            </span>
            Continue with GitHub
          </button>
          <button
            type="button"
            onClick={() => onSignIn('Guest')}
            className="flex w-full items-center justify-center gap-2 rounded-xl border border-dashed border-slate-300 dark:border-slate-700 py-2.5 text-xs font-semibold text-slate-600 dark:text-slate-300 hover:bg-slate-100 dark:hover:bg-slate-900"
          >
            <UserCheck className="h-4 w-4 text-teal-600 dark:text-teal-400" />
            Continue as Guest
          </button>
        </div>
      </div>

      <div className="mt-6 flex items-center gap-2 rounded-xl bg-slate-100 dark:bg-slate-900 px-3 py-2.5 text-[11px] text-slate-500 dark:text-slate-400">
        <ShieldCheck className="h-4 w-4 shrink-0 text-teal-600 dark:text-teal-400" />
        <span>Protected by Firebase App Check · UI prototype sign-in state</span>
      </div>
    </div>
  );
};
