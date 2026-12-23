import React, { useEffect, useState } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/router';
import {
  AiOutlineDashboard, AiOutlineShopping, AiOutlineAppstore, AiOutlineFileText, AiOutlineTeam,
  AiOutlineStar, AiOutlineBarChart, AiOutlineLogout, AiOutlineShop, AiOutlineMenu, AiOutlineClose,
} from 'react-icons/ai';
import { BsMoon, BsSun } from 'react-icons/bs';
import { useStateContext } from '../context/StateContext';
import VoiceLogo from './VoiceLogo';

const NAV = [
  { href: '/admin', label: 'Dashboard', icon: AiOutlineDashboard },
  { href: '/admin/products', label: 'Products', icon: AiOutlineShopping },
  { href: '/admin/categories', label: 'Categories', icon: AiOutlineAppstore },
  { href: '/admin/orders', label: 'Orders', icon: AiOutlineFileText },
  { href: '/admin/users', label: 'Users', icon: AiOutlineTeam },
  { href: '/admin/reviews', label: 'Reviews', icon: AiOutlineStar },
  { href: '/admin/analytics', label: 'Analytics', icon: AiOutlineBarChart },
];

// Rendered once by Layout for every /admin page, so the sidebar stays mounted between pages (no flicker).
// The page itself only mounts once the saved login has been restored, so pages no longer bounce through /login on refresh.
const AdminShell = ({ children }) => {
  const router = useRouter();
  const { user, isAuthenticated, loading: authLoading, logout } = useStateContext();
  const [menuOpen, setMenuOpen] = useState(false);
  const [theme, setTheme] = useState('light');

  const isAdmin = isAuthenticated && user?.role === 'ROLE_ADMIN';

  useEffect(() => {
    if (authLoading) return;
    if (!isAuthenticated) router.replace('/login');
    else if (user && user.role !== 'ROLE_ADMIN') router.replace('/');
  }, [authLoading, isAuthenticated, user]);

  useEffect(() => { setTheme(document.documentElement.dataset.theme || 'light'); }, []);
  useEffect(() => { setMenuOpen(false); }, [router.pathname]);

  const toggleTheme = () => {
    const next = theme === 'dark' ? 'light' : 'dark';
    document.documentElement.dataset.theme = next;
    localStorage.setItem('theme', next);
    setTheme(next);
  };

  const handleLogout = async () => {
    await logout();
    router.push('/login');
  };

  const current = NAV.find((item) => item.href === router.pathname) || NAV[0];
  const initials = `${user?.firstName?.[0] || ''}${user?.lastName?.[0] || ''}`.toUpperCase() || 'A';

  return (
    <div className={`adm ${menuOpen ? 'adm-menu-open' : ''}`}>
      <aside className='adm-sidebar'>
        <Link href='/admin'>
          <a className='adm-brand'>
            <VoiceLogo />
            <span>Voi<b>Shop</b><small>Admin</small></span>
          </a>
        </Link>

        <nav className='adm-nav' aria-label='Admin'>
          <p className='adm-nav-label'>Manage</p>
          {NAV.map(({ href, label, icon: Icon }) => (
            <Link key={href} href={href}>
              <a className={`adm-nav-link ${router.pathname === href ? 'is-current' : ''}`} aria-current={router.pathname === href ? 'page' : undefined}>
                <Icon aria-hidden='true' />
                <span>{label}</span>
              </a>
            </Link>
          ))}
        </nav>

        <div className='adm-sidebar-foot'>
          <Link href='/'>
            <a className='adm-nav-link'><AiOutlineShop aria-hidden='true' /><span>View store</span></a>
          </Link>
          <button type='button' className='adm-nav-link adm-logout' onClick={handleLogout}>
            <AiOutlineLogout aria-hidden='true' /><span>Log out</span>
          </button>
        </div>
      </aside>

      <button type='button' className='adm-scrim' aria-label='Close menu' onClick={() => setMenuOpen(false)} />

      <div className='adm-main'>
        <header className='adm-topbar'>
          <button type='button' className='adm-icon-btn adm-menu-btn' aria-label={menuOpen ? 'Close menu' : 'Open menu'} onClick={() => setMenuOpen(!menuOpen)}>
            {menuOpen ? <AiOutlineClose /> : <AiOutlineMenu />}
          </button>
          <div className='adm-crumbs'>
            <span>Admin</span>
            <span aria-hidden='true'>/</span>
            <strong>{current.label}</strong>
          </div>
          <div className='adm-topbar-actions'>
            <button type='button' className='adm-icon-btn' onClick={toggleTheme} aria-label={theme === 'dark' ? 'Switch to light mode' : 'Switch to dark mode'}>
              {theme === 'dark' ? <BsSun /> : <BsMoon />}
            </button>
            <div className='adm-user'>
              <span className='adm-avatar' aria-hidden='true'>{initials}</span>
              <span className='adm-user-text'>
                <strong>{user?.firstName || 'Admin'} {user?.lastName || ''}</strong>
                <small>Administrator</small>
              </span>
            </div>
          </div>
        </header>

        <div className='adm-content'>
          {isAdmin ? children : (
            <div className='loading-container'>
              <div className='loading-spinner' />
              <p>Checking access...</p>
            </div>
          )}
        </div>
      </div>
    </div>
  );
};

export default AdminShell;
