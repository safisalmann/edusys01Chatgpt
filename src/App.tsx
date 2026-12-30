import { BookOpen, ClipboardList, GraduationCap, ScanLine, ShieldCheck, Users } from 'lucide-react';

const modules = [
  { icon: Users, title: 'Student Management', detail: 'Student profiles, classes, enrollment and status', status: 'Planned' },
  { icon: BookOpen, title: 'Question Bank & Maker', detail: 'Create, organize and import MCQ questions', status: 'Source integration pending' },
  { icon: ClipboardList, title: 'Online Examination', detail: 'Exam sessions, autosave, submission and results', status: 'Planned' },
  { icon: ScanLine, title: 'Offline OMR Examination', detail: 'Exam-code based image upload, roll and set detection', status: 'OMR integration pending' },
  { icon: GraduationCap, title: 'Learning Materials', detail: 'Study resources and solution access', status: 'Planned' },
  { icon: ShieldCheck, title: 'Admin & Teacher Portal', detail: 'Shared staff portal with role-based permissions', status: 'Planned' }
];

export default function App() {
  return (
    <main className="shell">
      <header className="topbar">
        <a className="brand" href="/" aria-label="EduSys home"><span className="brand-mark">E</span><span>EduSys</span></a>
        <span className="env-label">PLATFORM FOUNDATION</span>
      </header>
      <section className="hero">
        <div className="eyebrow">EDUCATION · EXAMINATION · ANALYTICS</div>
        <h1>একটি সমন্বিত শিক্ষা ও পরীক্ষা ব্যবস্থাপনা প্ল্যাটফর্ম</h1>
        <p>শিক্ষার্থী, শিক্ষক, অনলাইন পরীক্ষা এবং Offline OMR ফলাফল—একটি নিরাপদ ও সমন্বিত সিস্টেমে।</p>
        <div className="stats">
          <div><strong>1,200</strong><span>Target students</span></div>
          <div><strong>300</strong><span>Concurrent exam users</span></div>
          <div><strong>2</strong><span>Exam modes</span></div>
        </div>
      </section>
      <section className="section-head"><div><span className="eyebrow">SYSTEM BLUEPRINT</span><h2>Platform modules</h2></div><span className="count">06 MODULES</span></section>
      <section className="grid">
        {modules.map(({icon: Icon, title, detail, status}, i) => (
          <article className="module" key={title}>
            <div className="module-top"><span className="module-icon"><Icon size={20}/></span><span className="number">0{i + 1}</span></div>
            <h3>{title}</h3><p>{detail}</p><span className="status">{status}</span>
          </article>
        ))}
      </section>
      <footer>EduSys · Built incrementally with Supabase and Vercel</footer>
    </main>
  );
}