import { useEffect, useState, type FormEvent } from 'react';
import { BookOpen, ClipboardList, GraduationCap, LogOut, ScanLine, ShieldCheck, Users, LoaderCircle, LockKeyhole } from 'lucide-react';
import type { Session } from '@supabase/supabase-js';
import { isSupabaseConfigured, supabase } from './lib/supabase';

type Profile = {
  id: string;
  full_name: string;
  role: 'student' | 'staff';
  staff_title: 'admin' | 'teacher' | null;
  status: 'pending' | 'active' | 'suspended';
  phone: string | null;
};

const modules = [
  { icon: Users, title: 'Student Management', detail: 'Student profiles, class enrollment and academic records', status: 'Next module' },
  { icon: BookOpen, title: 'Question Bank & Maker', detail: 'MCQ authoring, scientific keyboard, images and JSON import/export', status: 'Source integration pending' },
  { icon: ClipboardList, title: 'Online Examination', detail: 'Timed exams, autosave, submission and evaluation', status: 'Planned' },
  { icon: ScanLine, title: 'Offline OMR Examination', detail: 'Exam-code batch upload, roll + set detection and review queue', status: 'Scanner integration pending' },
  { icon: GraduationCap, title: 'Learning Materials', detail: 'Study resources, solutions and student access', status: 'Planned' },
  { icon: ShieldCheck, title: 'Results & Analytics', detail: 'Online and OMR marks, correct, incorrect and skipped counts', status: 'Planned' }
];

export default function App() {
  const [session, setSession] = useState<Session | null>(null);
  const [profile, setProfile] = useState<Profile | null>(null);
  const [profileLoading, setProfileLoading] = useState(false);
  const [mode, setMode] = useState<'login' | 'signup' | 'reset'>('login');
  const [fullName, setFullName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [busy, setBusy] = useState(false);
  const [notice, setNotice] = useState('');
  const [error, setError] = useState('');

  useEffect(() => {
    if (!supabase) return;
    supabase.auth.getSession().then(({ data }) => setSession(data.session));
    const { data: { subscription } } = supabase.auth.onAuthStateChange((_event, nextSession) => {
      setSession(nextSession);
      setProfile(null);
    });
    return () => subscription.unsubscribe();
  }, []);

  useEffect(() => {
    if (!supabase || !session?.user) {
      setProfile(null);
      return;
    }
    let alive = true;
    setProfileLoading(true);
    supabase.from('profiles').select('id,full_name,role,staff_title,status,phone')
      .eq('id', session.user.id).single()
      .then(({ data, error: fetchError }) => {
        if (!alive) return;
        if (fetchError) setError(fetchError.message);
        else setProfile(data as Profile);
        setProfileLoading(false);
      });
    return () => { alive = false; };
  }, [session]);

  async function submitAuth(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!supabase) return;
    setBusy(true); setError(''); setNotice('');
    try {
      if (mode === 'signup') {
        const { error: authError } = await supabase.auth.signUp({
          email: email.trim(),
          password,
          options: { data: { full_name: fullName.trim() } }
        });
        if (authError) throw authError;
        setNotice('Account request created. Email confirmation may be required before sign-in. New accounts remain pending until staff approval.');
        setMode('login');
      } else if (mode === 'reset') {
        const { error: authError } = await supabase.auth.resetPasswordForEmail(email.trim());
        if (authError) throw authError;
        setNotice('If the email is registered, a password reset link has been sent.');
      } else {
        const { error: authError } = await supabase.auth.signInWithPassword({ email: email.trim(), password });
        if (authError) throw authError;
      }
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Something went wrong. Please try again.');
    } finally {
      setBusy(false);
    }
  }

  async function signOut() {
    if (!supabase) return;
    await supabase.auth.signOut();
    setProfile(null);
    setNotice('You have signed out.');
  }

  if (!isSupabaseConfigured || !supabase) {
    return <main className="auth-shell"><div className="auth-card config-card">
      <div className="brand"><span className="brand-mark">E</span><span>EduSys</span></div>
      <div className="eyebrow">SUPABASE CONNECTION REQUIRED</div>
      <h1>Connect your project</h1>
      <p>The website is ready, but the Supabase public connection settings are not configured in Vercel yet.</p>
      <ol><li>Open Vercel → Project → Settings → Environment Variables.</li><li>Add <code>VITE_SUPABASE_URL</code> with your project URL.</li><li>Add <code>VITE_SUPABASE_PUBLISHABLE_KEY</code> with the publishable key.</li><li>Redeploy the project.</li></ol>
      <p className="security-note">Never add a Supabase secret key or service-role key to Vercel browser environment variables.</p>
    </div></main>;
  }

  if (!session) {
    const heading = mode === 'signup' ? 'Create student account' : mode === 'reset' ? 'Reset password' : 'Welcome back';
    return <main className="auth-shell">
      <div className="auth-card">
        <div className="brand"><span className="brand-mark">E</span><span>EduSys</span></div>
        <div className="eyebrow">EDUCATION · EXAMINATION · RESULTS</div>
        <h1>{heading}</h1>
        <p className="auth-intro">Sign in to your education platform account.</p>
        <form onSubmit={submitAuth} className="auth-form">
          {mode === 'signup' && <label>Full name<input value={fullName} onChange={e => setFullName(e.target.value)} autoComplete="name" required maxLength={120} placeholder="Your full name" /></label>}
          <label>Email address<input type="email" value={email} onChange={e => setEmail(e.target.value)} autoComplete="email" required placeholder="name@example.com" /></label>
          {mode !== 'reset' && <label>Password<input type="password" value={password} onChange={e => setPassword(e.target.value)} autoComplete={mode === 'login' ? 'current-password' : 'new-password'} required minLength={8} placeholder="At least 8 characters" /></label>}
          {error && <div className="alert error" role="alert">{error}</div>}
          {notice && <div className="alert success" role="status">{notice}</div>}
          <button className="primary-button" disabled={busy}>{busy ? <LoaderCircle className="spin" size={18}/> : <LockKeyhole size={17}/>} {mode === 'signup' ? 'Create account' : mode === 'reset' ? 'Send reset link' : 'Sign in'}</button>
        </form>
        <div className="auth-links">
          {mode === 'login' && <><button onClick={() => {setMode('reset');setError('');setNotice('');}}>Forgot password?</button><button onClick={() => {setMode('signup');setError('');setNotice('');}}>Create student account</button></>}
          {mode !== 'login' && <button onClick={() => {setMode('login');setError('');setNotice('');}}>Back to sign in</button>}
        </div>
        <p className="auth-foot">Staff accounts are created and approved by the platform administrator.</p>
      </div>
    </main>;
  }

  if (profileLoading) return <main className="loading-screen"><LoaderCircle className="spin" size={28}/> Loading your profile…</main>;
  if (!profile) return <main className="auth-shell"><div className="auth-card"><h1>Profile unavailable</h1><p>Your account is signed in, but its profile could not be loaded. Please contact the administrator.</p>{error && <div className="alert error">{error}</div>}<button className="primary-button" onClick={signOut}>Sign out</button></div></main>;
  if (profile.status !== 'active') return <main className="auth-shell"><div className="auth-card"><div className="brand"><span className="brand-mark">E</span><span>EduSys</span></div><div className="eyebrow">ACCOUNT STATUS</div><h1>{profile.status === 'suspended' ? 'Account suspended' : 'Approval pending'}</h1><p>{profile.status === 'suspended' ? 'This account is currently suspended. Contact the coaching centre administrator.' : 'Your account has been created. A staff member must approve it before you can access student services.'}</p><button className="primary-button" onClick={signOut}><LogOut size={17}/> Sign out</button></div></main>;

  const isStaff = profile.role === 'staff';
  return <main className="app-shell">
    <header className="app-topbar"><div className="brand"><span className="brand-mark">E</span><span>EduSys</span></div><div className="user-area"><div><strong>{profile.full_name || session.user.email}</strong><small>{isStaff ? (profile.staff_title || 'Staff') : 'Student'}</small></div><button className="icon-button" onClick={signOut} aria-label="Sign out" title="Sign out"><LogOut size={18}/></button></div></header>
    <section className="welcome"><div className="eyebrow">{isStaff ? 'STAFF WORKSPACE' : 'STUDENT PORTAL'}</div><h1>{isStaff ? 'Welcome to your workspace' : 'Welcome to EduSys'}</h1><p>{isStaff ? 'Manage students, questions, examinations and results from one place.' : 'Your exams, learning materials and results will appear here.'}</p></section>
    <section className="section-head"><div><div className="eyebrow">PLATFORM</div><h2>{isStaff ? 'Management modules' : 'Your learning space'}</h2></div><span className="count">EDUSYS</span></section>
    <section className="module-grid">{(isStaff ? modules : modules.filter(m => ['Online Examination','Offline OMR Examination','Learning Materials','Results & Analytics'].includes(m.title))).map(({icon: Icon,title,detail,status},i)=><article className="module-card" key={title}><div className="module-top"><span className="module-icon"><Icon size={20}/></span><span className="number">{String(i+1).padStart(2,'0')}</span></div><h3>{title}</h3><p>{detail}</p><span className="status">{status}</span></article>)}</section>
    <footer>EduSys · Secure access powered by Supabase Auth</footer>
  </main>;
}
