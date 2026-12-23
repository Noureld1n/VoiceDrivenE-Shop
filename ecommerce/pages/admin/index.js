import React, { useState, useEffect } from 'react';
import { AiOutlineAppstore, AiOutlineBarChart, AiOutlineDollar, AiOutlineFileText, AiOutlineShopping, AiOutlineStar, AiOutlineTeam } from 'react-icons/ai';
import { useRouter } from 'next/router';
import { useStateContext } from '../../context/StateContext';
import axios from 'axios';
import Cookies from 'js-cookie';

const AdminDashboard = () => {
  const { user, isAuthenticated } = useStateContext();
  const router = useRouter();
  const [stats, setStats] = useState({
    totalProducts: 0,
    totalOrders: 0,
    totalUsers: 0,
    totalRevenue: 0
  });
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    if (!isAuthenticated) {
      router.push('/login');
      return;
    }    if (user && user.role !== 'ROLE_ADMIN') {
      router.push('/');
      return;
    }

    fetchDashboardStats();
  }, [isAuthenticated, user, router]);  const fetchDashboardStats = async () => {
    try {
      setLoading(true);
      
      // Fetch dashboard statistics from Spring Boot backend using axios directly
      let productsResponse, ordersResponse, usersResponse;
        // Set up API base URL and authentication
      const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8080/api';
      const token = Cookies.get('authToken');
      
      // Create headers with auth token if available
      const headers = token ? { Authorization: `Bearer ${token}` } : {};
      
      try {
        // Get products data - we know it returns a paginated response with totalElements
        productsResponse = await axios.get(`${API_BASE_URL}/products`, { headers });
      } catch (error) {
        console.error('Error fetching products:', error);
        productsResponse = { data: { content: [], totalElements: 0 } };
      }
      
      try {
        // Get orders data
        // shortcut: loads up to 1000 orders in one page, move the totals to a backend endpoint if the shop grows past that
        ordersResponse = await axios.get(`${API_BASE_URL}/orders`, { headers, params: { size: 1000 } });
      } catch (error) {
        console.error('Error fetching orders from admin/all, trying alternative endpoint:', error);
        // Fallback to standard orders endpoint
        try {
          ordersResponse = await axios.get(`${API_BASE_URL}/orders`, { headers });
        } catch (secondError) {
          console.error('Error fetching orders from fallback endpoint:', secondError);
          ordersResponse = { data: [] };
        }
      }
      
      try {
        usersResponse = await axios.get(`${API_BASE_URL}/users`, { headers });
      } catch (error) {
        console.error('Error fetching users:', error);
        usersResponse = { data: [] };
      }
        // Calculate product count from paginated response
      const totalProducts = productsResponse.data?.totalElements || 0;
      
      // Calculate order count
      let orders = Array.isArray(ordersResponse.data) ? ordersResponse.data : 
                 (ordersResponse.data?.content ? ordersResponse.data.content : []);
      const totalOrders = orders.length;
      
      // Calculate user count
      let users = Array.isArray(usersResponse.data) ? usersResponse.data : 
               (usersResponse.data?.content ? usersResponse.data.content : []);
      const totalUsers = users.length;
        // Calculate total revenue
      const totalRevenue = orders.reduce((sum, order) => {
        const amount = order.totalPrice || order.totalAmount || order.total || 0;
        return sum + (parseFloat(amount) || 0);
      }, 0);
      
      setStats({
        totalProducts,
        totalOrders,
        totalUsers,
        totalRevenue
      });
      
    } catch (error) {
      console.error('Error fetching dashboard stats:', error);
    } finally {
      setLoading(false);
    }
  };

  if (loading) {    return (
      <div className="loading-container">
        <div className="loading-spinner"></div>
        <p>Loading Admin Dashboard...</p>
      </div>
    );
  }
  if (!isAuthenticated || (user && user.role !== 'ROLE_ADMIN')) {
    return null;
  }

  return (
    <div className="admin-dashboard">
      <div className="admin-content-wrapper">
        <div className="admin-header">
          <h1>Admin Dashboard</h1>
          <p>Welcome back, {user?.firstName}</p>
        </div>

      <div className="stats-grid">
        <div className="stat-card">
          <div className="stat-icon tone-red"><AiOutlineShopping aria-hidden="true" /></div>
          <div className="stat-content">
            <h3>{stats.totalProducts}</h3>
            <p>Total Products</p>
          </div>
        </div>
        
        <div className="stat-card">
          <div className="stat-icon tone-blue"><AiOutlineFileText aria-hidden="true" /></div>
          <div className="stat-content">
            <h3>{stats.totalOrders}</h3>
            <p>Total Orders</p>
          </div>
        </div>
        
        <div className="stat-card">
          <div className="stat-icon tone-green"><AiOutlineTeam aria-hidden="true" /></div>
          <div className="stat-content">
            <h3>{stats.totalUsers}</h3>
            <p>Total Users</p>
          </div>
        </div>
          <div className="stat-card">
          <div className="stat-icon tone-amber"><AiOutlineDollar aria-hidden="true" /></div>
          <div className="stat-content">
            <h3>${typeof stats.totalRevenue === 'number' ? stats.totalRevenue.toFixed(2) : '0.00'}</h3>
            <p>Total Revenue</p>
          </div>
        </div>
      </div>

      <div className="admin-actions">
        <div className="action-grid">
          <button 
            className="admin-action-btn"
            onClick={() => router.push('/admin/products')}
          >
            <div className="action-icon"><AiOutlineShopping aria-hidden="true" /></div>
            <span>Manage Products</span>
          </button>
          
          <button 
            className="admin-action-btn"
            onClick={() => router.push('/admin/orders')}
          >
            <div className="action-icon"><AiOutlineFileText aria-hidden="true" /></div>
            <span>Manage Orders</span>
          </button>
          
          <button 
            className="admin-action-btn"
            onClick={() => router.push('/admin/users')}
          >
            <div className="action-icon"><AiOutlineTeam aria-hidden="true" /></div>
            <span>Manage Users</span>
          </button>
          
          <button 
            className="admin-action-btn"
            onClick={() => router.push('/admin/categories')}
          >
            <div className="action-icon"><AiOutlineAppstore aria-hidden="true" /></div>
            <span>Manage Categories</span>
          </button>
          
          <button 
            className="admin-action-btn"
            onClick={() => router.push('/admin/reviews')}
          >
            <div className="action-icon"><AiOutlineStar aria-hidden="true" /></div>
            <span>Manage Reviews</span>
          </button>
          
          <button 
            className="admin-action-btn"
            onClick={() => router.push('/admin/analytics')}
          >
            <div className="action-icon"><AiOutlineBarChart aria-hidden="true" /></div>
            <span>Analytics</span>          </button>
        </div>
      </div>
      </div>
    </div>
  );
};

export default AdminDashboard;
