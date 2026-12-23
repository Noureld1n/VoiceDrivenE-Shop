import React, { useState, useEffect } from 'react';
import Link from 'next/link';
import { useRouter } from 'next/router';
import { AiOutlineShopping, AiOutlineUser, AiOutlineDown, AiOutlineHeart } from 'react-icons/ai';
import { BsMoon, BsSun } from 'react-icons/bs';
import { BiCategoryAlt } from 'react-icons/bi';
import Cart from './Cart';
import VoiceLogo from './VoiceLogo';
import { SearchBar } from './SearchBar';
import { useStateContext } from '../context/StateContext';

// Category names must match what pages/index.js handles via voiceCommandCategory.
const navCategories = ['All Products', 'Electronics', 'Groceries', 'Wearings'];

// Class names here avoid "heart", "wishlist", "remove", "cancel" and "order":
// SpeechController clicks elements by matching those substrings.
const Navbar = () => {
  const router = useRouter();
  const { showCart, setShowCart, totalQuantities, user, isAuthenticated, logout, setVoiceCommandCategory, activeCategory } = useStateContext();
  const [showUserMenu, setShowUserMenu] = useState(false);
  // admins have no customer record: no orders, wishlist or cart for them in the store
  const isAdmin = user?.role === 'ADMIN' || user?.role === 'ROLE_ADMIN';
  const [isVisible, setIsVisible] = useState(true);
  const [lastScrollY, setLastScrollY] = useState(0);
  const [theme, setTheme] = useState('light');

  // pages/_document.js sets data-theme before first paint; read it back here
  useEffect(() => {
    setTheme(document.documentElement.dataset.theme || 'light');
  }, []);

  const toggleTheme = () => {
    const next = theme === 'dark' ? 'light' : 'dark';
    document.documentElement.dataset.theme = next;
    localStorage.setItem('theme', next);
    setTheme(next);
  };

  // Hide the header while scrolling down, bring it back when scrolling up
  useEffect(() => {
    const handleScroll = () => {
      const y = window.scrollY;
      if (showUserMenu) setShowUserMenu(false);
      if (y < 10 || y < lastScrollY) setIsVisible(true);
      else if (y > 160) setIsVisible(false);
      setLastScrollY(y);
    };
    window.addEventListener('scroll', handleScroll, { passive: true });
    return () => window.removeEventListener('scroll', handleScroll);
  }, [lastScrollY, showUserMenu]);

  const handleLogout = async () => {
    await logout();
    setShowUserMenu(false);
  };

  // Category links jump to the matching section of the home page
  const goToSection = (id) => {
    if (router.pathname === '/') document.getElementById(id)?.scrollIntoView({ behavior: 'smooth' });
    else router.push(`/#${id}`);
  };

  const openCategory = (name) => {
    setVoiceCommandCategory(name);
    goToSection('shop-products');
  };

  return (
    <>
    <div className={`navbar-container ${isVisible ? 'navbar-visible' : 'navbar-hidden'}`}>
      <div className='nav-main'>
        <div className='nav-inner'>
          <Link href="/">
            <a className='nav-brand'>
              <VoiceLogo />
              <span className='nav-brand-name'>Voi<span>Shop</span></span>
            </a>
          </Link>

          <div className='navbar-search'>
            <SearchBar placeholder="Search for products, brands and more..." />
          </div>

          <div className='navbar-actions'>
            {isAuthenticated ? (
              <div className='user-menu-container'>
                <button type='button' className='user-menu-trigger' onClick={() => setShowUserMenu(!showUserMenu)}>
                  <AiOutlineUser />
                  <span className='nav-action-text'>
                    <small>Hello,</small>
                    <span className='user-name'>{user?.firstName || 'User'}</span>
                  </span>
                  <AiOutlineDown />
                </button>
                {showUserMenu && (
                  <div className='user-dropdown'>
                    <Link href="/profile"><div className='dropdown-item' onClick={() => setShowUserMenu(false)}>Profile</div></Link>
                    {!isAdmin && (
                      <>
                        <Link href="/orders"><div className='dropdown-item' onClick={() => setShowUserMenu(false)}>Orders</div></Link>
                        <Link href="/wishlist"><div className='dropdown-item' onClick={() => setShowUserMenu(false)}>Wishlist</div></Link>
                      </>
                    )}
                    {isAdmin && (
                      <>
                        <div className='dropdown-divider'></div>
                        <Link href="/admin"><div className='dropdown-item admin-item' onClick={() => setShowUserMenu(false)}>Admin Dashboard</div></Link>
                      </>
                    )}
                    <div className='dropdown-divider'></div>
                    <button type='button' className='dropdown-item logout-btn' onClick={handleLogout}>Logout</button>
                  </div>
                )}
              </div>
            ) : (
              <div className='nav-account'>
                <AiOutlineUser />
                <span className='nav-action-text'>
                  <small>Welcome</small>
                  <span>
                    <Link href="/login"><a className='nav-account-link'>Sign in</a></Link>
                    {' / '}
                    <Link href="/register"><a className='nav-account-link'>Register</a></Link>
                  </span>
                </span>
              </div>
            )}

            <button type='button' className='nav-icon-link nav-theme-toggle' onClick={toggleTheme}
              aria-label={theme === 'dark' ? 'Switch to light mode' : 'Switch to dark mode'}>
              {theme === 'dark' ? <BsSun /> : <BsMoon />}
            </button>

            {!isAdmin && (
              <>
                <Link href={isAuthenticated ? '/wishlist' : '/login'}>
                  <a className='nav-icon-link' aria-label="Saved items">
                    <AiOutlineHeart />
                  </a>
                </Link>

                <button type='button' className='cart-icon' onClick={() => setShowCart(true)} aria-label="Open cart">
                  <AiOutlineShopping />
                  <span className='cart-item-qty'>{totalQuantities}</span>
                </button>
              </>
            )}
          </div>
        </div>
      </div>

      <nav className='nav-categories'>
        <div className='nav-inner'>
          <button type='button' className='nav-categories-all' onClick={() => goToSection('shop-categories')} aria-label='Browse categories'>
            <BiCategoryAlt aria-hidden='true' /> <span className='nav-categories-label'>Browse categories</span>
          </button>
          {navCategories.map((name) => (
            <button
              key={name}
              type='button'
              className={`nav-category-link ${activeCategory === name ? 'is-current' : ''}`}
              aria-current={activeCategory === name ? 'true' : undefined}
              onClick={() => openCategory(name)}
            >
              {name}
            </button>
          ))}
          <span className='nav-voice-status'><span className='nav-voice-dot' /> Voice control on</span>
        </div>
      </nav>
    </div>
    {/* Outside the header: its hide-on-scroll transform would otherwise move the fixed cart drawer */}
    {!isAdmin && <Cart open={showCart} />}
    </>
  );
};

export default Navbar;
