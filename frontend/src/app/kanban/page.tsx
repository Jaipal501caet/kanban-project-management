'use client';

import { useEffect, useState } from 'react';
import { isAuthenticated } from '@/lib/auth';
import { KanbanBoard } from '@/components/KanbanBoard';

export default function KanbanPage() {
  const [mounted, setMounted] = useState(false);
  const [authenticated, setAuthenticated] = useState(false);

  useEffect(() => {
    setMounted(true);
    const isAuth = isAuthenticated();
    setAuthenticated(isAuth);

    // Redirect to login if not authenticated
    if (!isAuth) {
      window.location.href = '/';
    }
  }, []);

  if (!mounted || !authenticated) {
    return null;
  }

  return <KanbanBoard />;
}
