import React from 'react';
import Head from 'next/head';
import { useRouter } from 'next/router';
import Navbar from './Navbar';
import FooterBanner from './FooterBanner';
import SpeechController from './SpeechController';
import AdminShell from './AdminShell';

const Layout = ({children}) => {
  const router = useRouter();
  const isAdminPage = router.pathname.startsWith('/admin');
  return (
    <div className={`layout ${isAdminPage ? 'admin-layout' : ''}`}>
      <Head>
        <title>
          {isAdminPage ? 'Admin Dashboard - Lasheen Store' : 'Lasheen Store'}
        </title>
      </Head>
      {!isAdminPage && (
        // Background echoes: sound rings spreading from the mic button and from the top left (CSS in styles/global/08-theme-background.css)
        <div className='bg-echoes' aria-hidden='true'>
          <div className='bg-echo-source bg-echo-mic'><span /><span /><span /><span /></div>
          <div className='bg-echo-source bg-echo-far'><span /><span /><span /></div>
        </div>
      )}
      {!isAdminPage && (
        <header>
          <Navbar />
        </header>
      )}
      <main className={`main-container ${isAdminPage ? 'admin-main' : ''}`}>
        {isAdminPage ? <AdminShell>{children}</AdminShell> : children}
      </main>
      {!isAdminPage && (
        <footer>
          <FooterBanner />
        </footer>
      )}
      {!isAdminPage && <SpeechController />}
    </div>
  )
}

export default Layout
