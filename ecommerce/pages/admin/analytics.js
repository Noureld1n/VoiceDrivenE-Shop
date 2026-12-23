import React, { useState, useEffect } from 'react';
import { AiOutlineBarChart, AiOutlineDollar, AiOutlineInbox } from 'react-icons/ai';
import { useRouter } from 'next/router';
import { useStateContext } from '../../context/StateContext';
import axios from 'axios';
import Cookies from 'js-cookie';

const AdminAnalytics = () => {
  const { user, isAuthenticated } = useStateContext();
  const router = useRouter();
  const [loading, setLoading] = useState(true);
  const [analytics, setAnalytics] = useState({
    totalRevenue: 0,
    totalOrders: 0,
    averageOrderValue: 0,
    ordersByStatus: {},
    revenueByMonth: {},
    topProducts: [],
    orderTrends: []
  });
  const [dateRange, setDateRange] = useState({
    startDate: new Date(new Date().getFullYear(), 0, 1).toISOString().split('T')[0], // Start of year
    endDate: new Date().toISOString().split('T')[0] // Today
  });

  // Setup API config
  const getApiConfig = () => {
    const API_BASE_URL = process.env.NEXT_PUBLIC_API_URL || 'http://localhost:8080/api';
    const token = Cookies.get('authToken');
    const headers = token ? { Authorization: `Bearer ${token}` } : {};
    return { baseURL: API_BASE_URL, headers };
  };

  useEffect(() => {
    if (!isAuthenticated) {
      router.push('/login');
      return;
    }

    if (user && user.role !== 'ROLE_ADMIN') {
      router.push('/');
      return;
    }

    fetchAnalytics();
  }, [isAuthenticated, user, router, dateRange]);

  const fetchAnalytics = async () => {
    try {
      setLoading(true);
      const { baseURL, headers } = getApiConfig();

      // Fetch orders data
      // shortcut: loads up to 1000 orders in one page, move the totals to a backend endpoint if the shop grows past that
      const ordersResponse = await axios.get(`${baseURL}/orders`, { headers, params: { size: 1000 } });
      let orders = [];
      
      if (ordersResponse.data.content) {
        orders = ordersResponse.data.content;
      } else if (Array.isArray(ordersResponse.data)) {
        orders = ordersResponse.data;
      }

      // Fetch products data for top products analysis
      const productsResponse = await axios.get(`${baseURL}/products`, { headers });
      let products = [];
      
      if (productsResponse.data.content) {
        products = productsResponse.data.content;
      } else if (Array.isArray(productsResponse.data)) {
        products = productsResponse.data;
      }

      // Filter orders by date range
      const filteredOrders = orders.filter(order => {
        const orderDate = new Date(order.creationDate);
        const start = new Date(`${dateRange.startDate}T00:00:00`);
        const end = new Date(`${dateRange.endDate}T23:59:59.999`); // include the whole end day
        return orderDate >= start && orderDate <= end;
      });

      // Calculate analytics
      const totalRevenue = filteredOrders.reduce((sum, order) => {
        return sum + (parseFloat(order.totalPrice || order.totalAmount || 0));
      }, 0);

      const totalOrders = filteredOrders.length;
      const averageOrderValue = totalOrders > 0 ? totalRevenue / totalOrders : 0;

      // Orders by status
      const ordersByStatus = filteredOrders.reduce((acc, order) => {
        const status = order.orderStatus || order.status || 'Unknown';
        acc[status] = (acc[status] || 0) + 1;
        return acc;
      }, {});

      // Revenue by month
      const revenueByMonth = filteredOrders.reduce((acc, order) => {
        const d = new Date(order.creationDate);
        const month = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`;
        acc[month] = (acc[month] || 0) + parseFloat(order.totalPrice || order.totalAmount || 0);
        return acc;
      }, {});

      // Top products (based on order items)
      const productSales = {};
      filteredOrders.forEach(order => {
        if (order.orderItems) {
          order.orderItems.forEach(item => {
            const productId = item.productId;
            if (!productSales[productId]) {
              productSales[productId] = {
                productId,
                productName: item.productName || 'Unknown Product',
                totalQuantity: 0,
                totalRevenue: 0
              };
            }
            productSales[productId].totalQuantity += item.quantity || 0;
            productSales[productId].totalRevenue += parseFloat(item.subtotal || item.priceAtPurchase * item.quantity || 0);
          });
        }
      });

      const topProducts = Object.values(productSales)
        .sort((a, b) => b.totalRevenue - a.totalRevenue)
        .slice(0, 10);

      // Order trends (last 7 days)
      const last7Days = Array.from({ length: 7 }, (_, i) => {
        const date = new Date();
        date.setDate(date.getDate() - i);
        return date.toISOString().split('T')[0];
      }).reverse();

      const orderTrends = last7Days.map(date => {
        const ordersOnDate = filteredOrders.filter(order => 
          new Date(order.creationDate).toISOString().split('T')[0] === date
        );
        return {
          date: new Date(date).toLocaleDateString('en-US', { month: 'short', day: 'numeric' }),
          orders: ordersOnDate.length,
          revenue: ordersOnDate.reduce((sum, order) => 
            sum + parseFloat(order.totalPrice || order.totalAmount || 0), 0
          )
        };
      });

      setAnalytics({
        totalRevenue,
        totalOrders,
        averageOrderValue,
        ordersByStatus,
        revenueByMonth,
        topProducts,
        orderTrends
      });

    } catch (error) {
      console.error('Error fetching analytics:', error);
    } finally {
      setLoading(false);
    }
  };

  const formatCurrency = (amount) => {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD'
    }).format(amount);
  };

  const getStatusColor = (status) => {
    const colors = {
      Pending: '#d97706',
      Processing: '#3b82f6',
      Shipped: '#8b5cf6',
      Delivered: '#16a34a',
      Cancelled: '#f02d34'
    };
    return colors[status] || '#666';
  };

  // full spinner only on the first load; date changes keep the charts on screen
  if (loading && analytics.orderTrends.length === 0) {
    return (
      <div className="loading-container">
        <div className="loading-spinner"></div>
        <p>Loading Analytics...</p>
      </div>
    );
  }

  if (!isAuthenticated || (user && user.role !== 'ROLE_ADMIN')) {
    return null;
  }

  const formatShort = (n) => (n >= 1000 ? `$${(n / 1000).toFixed(1)}k` : `$${Math.round(n)}`);
  const monthLabel = (key) => {
    const [y, m] = key.split('-');
    return new Date(y, m - 1, 1).toLocaleDateString('en-US', { month: 'short' });
  };
  const STATUS_ORDER = ['Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled'];
  const monthEntries = Object.entries(analytics.revenueByMonth).sort(([a], [b]) => a.localeCompare(b));
  const maxMonth = Math.max(0, ...monthEntries.map(([, v]) => v)) || 1;
  const statusEntries = Object.entries(analytics.ordersByStatus)
    .sort(([a], [b]) => (STATUS_ORDER.indexOf(a) + 1 || 99) - (STATUS_ORDER.indexOf(b) + 1 || 99));
  const maxTrend = Math.max(0, ...analytics.orderTrends.map(t => t.orders)) || 1;
  const weekOrders = analytics.orderTrends.reduce((sum, t) => sum + t.orders, 0);
  const weekRevenue = analytics.orderTrends.reduce((sum, t) => sum + t.revenue, 0);
  const topMax = analytics.topProducts[0]?.totalRevenue || 1;
  const pct = (count) => (analytics.totalOrders ? (count / analytics.totalOrders) * 100 : 0);

  return (
    <div className="admin-analytics">
      <div className="admin-content-wrapper">
        <div className="admin-header">
          <h1>Analytics Dashboard</h1>
          <p>Comprehensive insights into your business performance</p>
        </div>

        {/* Date Range Filter */}
        <div className="filters-section">
          <div className="filter-group">
            <label>Date Range:</label>
            <div className="date-range">
              <input
                type="date"
                value={dateRange.startDate}
                onChange={(e) => setDateRange({...dateRange, startDate: e.target.value})}
              />
              <span>to</span>
              <input
                type="date"
                value={dateRange.endDate}
                onChange={(e) => setDateRange({...dateRange, endDate: e.target.value})}
              />
            </div>
          </div>
        </div>

        {/* Key Metrics */}
        <div className="analytics-overview">
          <div className="metric-card">
            <div className="metric-icon tone-amber"><AiOutlineDollar aria-hidden="true" /></div>
            <div className="metric-info">
              <h3>{formatCurrency(analytics.totalRevenue)}</h3>
              <p>Total Revenue</p>
            </div>
          </div>
          <div className="metric-card">
            <div className="metric-icon tone-blue"><AiOutlineInbox aria-hidden="true" /></div>
            <div className="metric-info">
              <h3>{analytics.totalOrders}</h3>
              <p>Total Orders</p>
            </div>
          </div>
          <div className="metric-card">
            <div className="metric-icon tone-green"><AiOutlineBarChart aria-hidden="true" /></div>
            <div className="metric-info">
              <h3>{formatCurrency(analytics.averageOrderValue)}</h3>
              <p>Average Order Value</p>
            </div>
          </div>
        </div>

        {/* Charts Section */}
        <div className="analytics-charts">
          <section className="chart-card chart-revenue">
            <header className="chart-head">
              <h3>Revenue by Month</h3>
              <span className="chart-meta">{formatCurrency(analytics.totalRevenue)} total</span>
            </header>
            {monthEntries.length ? (
              <div className="col-chart">
                {monthEntries.map(([key, revenue]) => (
                  <div key={key} className="col" title={`${monthLabel(key)} ${key.slice(0, 4)}: ${formatCurrency(revenue)}`}>
                    <span className="col-value">{formatShort(revenue)}</span>
                    <div className="col-track">
                      <div className="col-fill" style={{ height: `${(revenue / maxMonth) * 100}%` }}></div>
                    </div>
                    <span className="col-label">{monthLabel(key)}</span>
                  </div>
                ))}
              </div>
            ) : (
              <p className="chart-empty">No orders in this date range</p>
            )}
          </section>

          <section className="chart-card chart-status">
            <header className="chart-head">
              <h3>Orders by Status</h3>
              <span className="chart-meta">{analytics.totalOrders} orders</span>
            </header>
            {statusEntries.length ? (
              <>
                <div className="status-stack" aria-hidden="true">
                  {statusEntries.map(([status, count]) => (
                    <span key={status} style={{ width: `${pct(count)}%`, backgroundColor: getStatusColor(status) }}></span>
                  ))}
                </div>
                <ul className="status-list">
                  {statusEntries.map(([status, count]) => (
                    <li key={status}>
                      <span className="status-dot" style={{ backgroundColor: getStatusColor(status) }}></span>
                      <span className="status-name">{status}</span>
                      <span className="status-count">{count}</span>
                      <span className="status-pct">{Math.round(pct(count))}%</span>
                    </li>
                  ))}
                </ul>
              </>
            ) : (
              <p className="chart-empty">No orders in this date range</p>
            )}
          </section>

          <section className="chart-card chart-top">
            <header className="chart-head">
              <h3>Top Products by Revenue</h3>
              <span className="chart-meta">Top {analytics.topProducts.length}</span>
            </header>
            {analytics.topProducts.length ? (
              <ol className="top-list" style={{ '--rows': Math.ceil(analytics.topProducts.length / 2) }}>
                {analytics.topProducts.map((product, index) => (
                  <li key={product.productId}>
                    <span className="product-rank">{index + 1}</span>
                    <div className="top-main">
                      <div className="top-row">
                        <span className="top-name" title={product.productName}>{product.productName}</span>
                        <span className="top-revenue">{formatCurrency(product.totalRevenue)}</span>
                      </div>
                      <div className="top-bar">
                        <span style={{ width: `${(product.totalRevenue / topMax) * 100}%` }}></span>
                      </div>
                      <span className="top-sold">{product.totalQuantity} sold</span>
                    </div>
                  </li>
                ))}
              </ol>
            ) : (
              <p className="chart-empty">No products sold in this date range</p>
            )}
          </section>

          <section className="chart-card chart-trends">
            <header className="chart-head">
              <h3>Order Trends (Last 7 Days)</h3>
              <span className="chart-meta">{weekOrders} orders · {formatShort(weekRevenue)}</span>
            </header>
            <div className="col-chart">
              {analytics.orderTrends.map((trend, index) => (
                <div key={index} className="col" title={`${trend.date}: ${trend.orders} orders, ${formatCurrency(trend.revenue)}`}>
                  <span className="col-value">{trend.orders}</span>
                  <div className="col-track">
                    <div className="col-fill" style={{ height: `${(trend.orders / maxTrend) * 100}%` }}></div>
                  </div>
                  <span className="col-label">{trend.date}</span>
                </div>
              ))}
            </div>
          </section>
        </div>
      </div>
    </div>
  );
};

export default AdminAnalytics;
