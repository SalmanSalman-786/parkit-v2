import { useEffect, useState } from "react";
import AdminLayout from "../layouts/AdminLayout";
import api from "../services/api";
import {
  ResponsiveContainer,
  AreaChart,
  Area,
  XAxis,
  YAxis,
  Tooltip,
  CartesianGrid,
} from "recharts";

import { Users, ShieldCheck, SquareParking, IndianRupee } from "lucide-react";

export default function Dashboard() {
  const [stats, setStats] = useState({});
  const [revenueTrend, setRevenueTrend] = useState([]);
  const [topParkings, setTopParkings] = useState([]);

  useEffect(() => {
    loadDashboard();
    loadRevenueTrend();
    loadTopParkings();
  }, []);

  const loadDashboard = async () => {
    try {
      const res = await api.get("/admin/dashboard");
      setStats(res.data);
    } catch (err) {
      console.error(err);
    }
  };

  const loadRevenueTrend = async () => {
    try {
      const res = await api.get("/admin/revenue/last7days");
      setRevenueTrend(res.data);
    } catch (err) {
      console.error(err);
    }
  };
  const loadTopParkings = async () => {
    try {
      const res = await api.get("/admin/revenue/parking");
      setTopParkings(res.data.slice(0, 5));
    } catch (err) {
      console.error(err);
    }
  };

  return (
    <AdminLayout>
      {/* 1. Welcome Banner */}
      <div className="relative overflow-hidden mb-8 p-6 md:p-8 rounded-3xl bg-gradient-to-r from-slate-900 via-indigo-950 to-slate-900 border border-slate-800 shadow-xl">
        {/* Background Effects */}
        <div className="absolute top-0 right-0 -mt-4 -mr-4 w-56 h-56 rounded-full bg-cyan-500/10 blur-3xl pointer-events-none" />
        <div className="absolute bottom-0 left-1/3 -mb-10 w-72 h-72 rounded-full bg-purple-500/10 blur-3xl pointer-events-none" />

        <div className="relative z-10 flex flex-col md:flex-row md:items-center md:justify-between gap-6">
          {/* Left Content */}
          <div>
            <h1 className="text-3xl font-extrabold text-white tracking-tight">
              Dashboard Overview
            </h1>

            <p className="mt-3 text-slate-400 text-sm leading-6 max-w-xl">
              Welcome back,{" "}
              <span className="text-cyan-400 font-semibold">Administrator</span>
              .
              <br />
              Monitor users, bookings, revenue and parking operations in real
              time.
            </p>
          </div>

          {/* Right Revenue Card */}
          <div className="bg-slate-900/70 backdrop-blur-md border border-slate-700 rounded-2xl px-6 py-5 min-w-[220px] text-center shadow-lg">
            <div className="text-xs uppercase tracking-widest text-slate-500 font-semibold">
              Today's Revenue
            </div>

            <div className="mt-2 text-4xl font-black text-green-400">
              ₹{stats.todayRevenue || 0}
            </div>

            <div className="mt-2 text-xs text-slate-500">
              Updated in real time
            </div>
          </div>
        </div>
      </div>
      {/* 2. Statistics Cards */}
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6 mb-8">
        {/* Card 1: Total Vehicles */}
        <div className="group p-6 rounded-2xl bg-slate-900 border border-slate-800/80 shadow-md hover:border-slate-700/80 transition-all duration-300 hover:-translate-y-1">
          <div className="flex justify-between items-start">
            <div>
              <span className="text-xs font-semibold text-slate-500 uppercase tracking-wider">
                Total Users
              </span>
              <h3 className="text-3xl font-extrabold text-slate-100 mt-2">
                {stats.totalUsers || 0}
              </h3>
            </div>
            <div className="p-3 rounded-xl bg-blue-500/10 text-blue-400 group-hover:bg-blue-500/20 group-hover:text-blue-300 transition-colors">
              <Users size={22} />
            </div>
          </div>
          <p className="text-xs text-slate-400 mt-4 flex items-center gap-1">
            <span className="text-green-400 font-semibold flex items-center">
              Live state
            </span>
            Registered Users
          </p>
        </div>

        {/* Card 2: Active Bookings */}
        <div className="group p-6 rounded-2xl bg-slate-900 border border-slate-800/80 shadow-md hover:border-slate-700/80 transition-all duration-300 hover:-translate-y-1">
          <div className="flex justify-between items-start">
            <div>
              <span className="text-xs font-semibold text-slate-500 uppercase tracking-wider">
                Total Guards
              </span>
              <h3 className="text-3xl font-extrabold text-slate-100 mt-2">
                {stats.totalGuards || 0}
              </h3>
            </div>
            <div className="p-3 rounded-xl bg-purple-500/10 text-purple-400 group-hover:bg-purple-500/20 group-hover:text-purple-300 transition-colors">
              <ShieldCheck size={22} />
            </div>
          </div>
          <p className="text-xs text-slate-400 mt-4">Active Guards</p>
        </div>

        {/* Card 3: Available Slots */}
        <div className="group p-6 rounded-2xl bg-slate-900 border border-slate-800/80 shadow-md hover:border-slate-700/80 transition-all duration-300 hover:-translate-y-1">
          <div className="flex justify-between items-start">
            <div>
              <span className="text-xs font-semibold text-slate-500 uppercase tracking-wider">
                Parking Lots
              </span>
              <h3 className="text-3xl font-extrabold text-slate-100 mt-2">
                {stats.totalParkings || 0}
              </h3>
            </div>
            <div className="p-3 rounded-xl bg-green-500/10 text-green-400 group-hover:bg-green-500/20 group-hover:text-green-300 transition-colors">
              <SquareParking size={22} />
            </div>
          </div>
          <p className="text-xs text-slate-400 mt-4">Available Locations</p>
        </div>

        {/* Card 4: Revenue Today */}
        <div className="group p-6 rounded-2xl bg-slate-900 border border-slate-800/80 shadow-md hover:border-slate-700/80 transition-all duration-300 hover:-translate-y-1">
          <div className="flex justify-between items-start">
            <div>
              <span className="text-xs font-semibold text-slate-500 uppercase tracking-wider">
                Today's Revenue
              </span>
              <h3 className="text-3xl font-extrabold text-slate-100 mt-2">
                ₹{stats.todayRevenue || 0}
              </h3>
            </div>
            <div className="p-3 rounded-xl bg-cyan-500/10 text-cyan-400 group-hover:bg-cyan-500/20 group-hover:text-cyan-300 transition-colors">
              <IndianRupee size={22} />
            </div>
          </div>
          <p className="text-xs text-slate-400 mt-4">Today's Earnings</p>
        </div>
      </div>

      {/* 4. Middle Section: Charts */}
      <div className="mb-8">
        {/* Revenue Trend Chart */}
        <div className="p-6 rounded-2xl bg-slate-900 border border-slate-800/80 shadow-md">
          <h3 className="text-base font-bold text-slate-100 mb-6">
            Last 7 Days Revenue
          </h3>
          <ResponsiveContainer width="100%" height={280}>
            <AreaChart data={revenueTrend}>
              <defs>
                <linearGradient id="revenueGrad" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="#10b981" stopOpacity={0.3} />
                  <stop offset="95%" stopColor="#10b981" stopOpacity={0} />
                </linearGradient>
              </defs>
              <CartesianGrid strokeDasharray="3 3" stroke="#1e293b" />
              <XAxis dataKey="date" stroke="#64748b" tick={{ fontSize: 11 }} />
              <YAxis stroke="#64748b" tick={{ fontSize: 11 }} />
              <Tooltip
                contentStyle={{
                  background: "#0f172a",
                  borderColor: "#334155",
                  borderRadius: "12px",
                  color: "#f8fafc",
                }}
              />
              <Area
                type="monotone"
                dataKey="revenue"
                stroke="#10b981"
                strokeWidth={2.5}
                fillOpacity={1}
                fill="url(#revenueGrad)"
              />
            </AreaChart>
          </ResponsiveContainer>
        </div>

        {/* Top Performing Parkings */}

        <div className="mt-8 p-6 rounded-2xl bg-slate-900 border border-slate-800 shadow-md">
          <div className="flex items-center justify-between mb-6">
            <h2 className="text-xl font-bold text-white">
              Top Performing Parkings
            </h2>

            <span className="text-xs text-slate-500">
              Today's Highest Revenue
            </span>
          </div>

          <div className="space-y-4">
            {topParkings.length === 0 ? (
              <p className="text-slate-500 text-sm">
                No revenue data available.
              </p>
            ) : (
              topParkings.map((parking, index) => (
                <div
                  key={parking.parkingId}
                  className="flex items-center justify-between p-4 rounded-xl bg-slate-800 hover:bg-slate-700 transition-all duration-300"
                >
                  <div className="flex items-center gap-4">
                    <div className="w-10 h-10 rounded-xl bg-cyan-500/10 text-cyan-400 font-bold flex items-center justify-center">
                      #{index + 1}
                    </div>

                    <div>
                      <div className="text-white font-semibold">
                        {parking.parkingName}
                      </div>

                      <div className="text-xs text-slate-500">
                        Parking Revenue
                      </div>
                    </div>
                  </div>

                  <div className="text-green-400 font-bold text-xl">
                    ₹{parking.revenue.toFixed(2)}
                  </div>
                </div>
              ))
            )}
          </div>
        </div>
      </div>
    </AdminLayout>
  );
}
