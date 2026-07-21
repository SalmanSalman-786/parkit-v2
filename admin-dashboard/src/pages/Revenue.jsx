import { useEffect, useState } from "react";
import AdminLayout from "../layouts/AdminLayout";
import api from "../services/api";
import { useNavigate } from "react-router-dom";

import {
  Calendar,
  ArrowRight,
  DollarSign,
  CreditCard,
  Receipt,
  Landmark,
  Wallet,
  CircleDollarSign,
  FileText,
} from "lucide-react";

function RevenueCard({ title, value, icon, clickable, onClick }) {
  return (
    <div
      onClick={onClick}
      className={`p-6 rounded-2xl bg-slate-900 border border-slate-800/80 shadow-md flex flex-col justify-between transition-all duration-200 ${
        clickable
          ? "hover:border-slate-700/80 cursor-pointer hover:shadow-lg"
          : "cursor-default"
      }`}
    >
      <div>
        <div className="flex justify-between items-center mb-4">
          <div>
            <p className="text-slate-500 text-xs font-bold uppercase tracking-wider">
              {title}
            </p>
          </div>

          {icon}
        </div>

        <div className="text-3xl font-extrabold text-slate-100 mt-3 tabular-nums">
          {value}
        </div>
      </div>

      {clickable && (
        <div className="mt-4 flex items-center gap-1.5 text-[10px] text-blue-400 hover:text-blue-300 font-bold uppercase tracking-wider">
          <span>Inspect Transactions</span>
          <ArrowRight size={10} />
        </div>
      )}
    </div>
  );
}

export default function Revenue() {
  const [selectedDate, setSelectedDate] = useState(
    new Date().toISOString().split("T")[0],
  );
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);
  const [parkingRevenue, setParkingRevenue] = useState([]);

  const navigate = useNavigate();

  useEffect(() => {
    loadRevenue(selectedDate);
    loadParkingRevenue(selectedDate);
  }, []);

  const loadRevenue = async (date) => {
    try {
      setLoading(true);
      const token = localStorage.getItem("accessToken");
      const res = await api.get(`/admin/revenue?date=${date}`, {
        headers: { Authorization: `Bearer ${token}` },
      });
      setData(res.data);
    } catch (err) {
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const loadParkingRevenue = async (date) => {
    try {
      const token = localStorage.getItem("accessToken");
      const res = await api.get(`/admin/revenue/parking?date=${date}`, {
        headers: { Authorization: `Bearer ${token}` },
      });
      setParkingRevenue(res.data);
    } catch (err) {
      console.error(err);
    }
  };

  const handleDateChange = (e) => {
    const date = e.target.value;
    setSelectedDate(date);
    loadRevenue(date);
    loadParkingRevenue(date);
  };

  return (
    <AdminLayout>
      {/* Title Header */}
      <div className="mb-8 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
          <h1 className="text-2xl md:text-3xl font-extrabold text-white tracking-tight">
            Revenue Analytics
          </h1>
          <p className="text-slate-400 text-sm mt-1">
            Track system earnings, refunds, and parking-wise yields
          </p>
        </div>
      </div>

      {/* Date Selector bar */}
      <div className="p-5 rounded-2xl bg-slate-900 border border-slate-800/80 mb-8 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div className="flex items-center gap-2 text-slate-330 text-sm font-bold">
          <Calendar size={18} className="text-blue-400" />
          <span>Select Revenue Date</span>
        </div>

        <input
          type="date"
          value={selectedDate}
          onChange={handleDateChange}
          className="px-4 py-2 bg-slate-955 border border-slate-800 focus:border-slate-700 focus:outline-none rounded-xl text-slate-300 text-xs cursor-pointer"
        />
      </div>

      {loading ? (
        <div className="flex items-center justify-center h-[40vh]">
          <div className="animate-spin rounded-full h-8 w-8 border-t-2 border-b-2 border-blue-500" />
        </div>
      ) : (
        <>
          {/* Revenue metrics cards with trends */}
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-6 gap-6 mb-8">
            <RevenueCard
              title="Booking Fee"
              value={`₹${data?.bookingFee || 0}`}
              icon={<DollarSign className="text-cyan-400" size={22} />}
            />

            <RevenueCard
              title="Booking Fee Refund"
              value={`₹${data?.bookingFeeRefund || 0}`}
              icon={<Receipt className="text-red-400" size={22} />}
            />

            <RevenueCard
              title="Assurance Deposit"
              value={`₹${data?.assuranceDeposit || 0}`}
              icon={<Landmark className="text-yellow-400" size={22} />}
            />

            <RevenueCard
              title="Deposit Refund"
              value={`₹${data?.assuranceDepositRefund || 0}`}
              icon={<CreditCard className="text-orange-400" size={22} />}
            />

            <RevenueCard
              title="Walk-in Revenue"
              value={`₹${data?.walkinRevenue || 0}`}
              icon={<Wallet className="text-green-400" size={22} />}
            />

            <RevenueCard
              title="Fine Revenue"
              value={`₹${data?.fineRevenue || 0}`}
              icon={<Receipt className="text-rose-400" size={22} />}
            />

            <RevenueCard
              title="Net Revenue"
              value={`₹${data?.netRevenue || 0}`}
              icon={<CircleDollarSign className="text-emerald-400" size={22} />}
            />

            <RevenueCard
              title="Transactions"
              value={data?.transactionCount || 0}
              icon={<FileText className="text-blue-400" size={22} />}
              clickable
              onClick={() =>
                navigate(`/revenue/transactions?date=${selectedDate}`)
              }
            />
          </div>

          {/* Parking-wise revenue leaderboard */}
          <div className="bg-slate-900 border border-slate-800/80 rounded-2xl overflow-hidden shadow-lg">
            <div className="px-6 py-5 border-b border-slate-850">
              <h2 className="text-base font-bold text-slate-105">
                Parking-wise Revenue
              </h2>
            </div>

            {parkingRevenue.length === 0 ? (
              <div className="p-8 text-center text-slate-500 font-semibold text-sm">
                No revenue found for the selected date.
              </div>
            ) : (
              <div className="overflow-x-auto">
                <table className="w-full text-left border-collapse text-xs sm:text-sm">
                  <thead>
                    <tr className="bg-slate-950/60 border-b border-slate-800 text-slate-505 font-bold uppercase tracking-wider">
                      <th className="p-4">Rank</th>
                      <th className="p-4">Parking</th>
                      <th className="p-4">Revenue</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-850 text-slate-300">
                    {parkingRevenue.map((parking, index) => (
                      <tr
                        key={parking.parkingId}
                        className="hover:bg-slate-850/30 transition-colors"
                      >
                        <td className="p-4 font-mono font-bold text-slate-400">
                          #{index + 1}
                        </td>
                        <td className="p-4 font-bold text-slate-100">
                          {parking.parkingName}
                        </td>
                        <td className="p-4 text-emerald-400 font-extrabold font-mono text-sm">
                          ₹{parking.revenue}
                        </td>
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            )}
          </div>
        </>
      )}
    </AdminLayout>
  );
}
