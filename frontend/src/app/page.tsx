'use client';

import { useEffect, useState } from 'react';
import { isAuthenticated } from '@/lib/auth';
import { LoginPage } from '@/components/LoginPage';
import { KanbanBoard } from '@/components/KanbanBoard';

export default function Home() {
  const [authenticated, setAuthenticated] = useState(false);
  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    setMounted(true);
    const isAuth = isAuthenticated();
    setAuthenticated(isAuth);

    // Redirect to /kanban if already logged in
    if (isAuth) {
      window.location.href = '/kanban';
    }
  }, []);

  if (!mounted) {
    return null;
  }

  return authenticated ? <KanbanBoard /> : <LoginPage />;
}
