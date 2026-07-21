import { useEffect, useState } from "react";
import { useParams } from "react-router-dom";
import { Clock, CalendarDays, Bike, Car, Save } from "lucide-react";

import AdminLayout from "../layouts/AdminLayout";
import api from "../services/api";
export default function TariffManagement() {
  const { id } = useParams();

  const HOURLY_SLABS = [
    { label: "Up to 2 Hours", maxValue: 120 },
    { label: "Up to 4 Hours", maxValue: 240 },
    { label: "Up to 8 Hours", maxValue: 480 },
    { label: "Up to 16 Hours", maxValue: 960 },
    { label: "Up to 24 Hours", maxValue: 1440 },
  ];

  const DAILY_SLABS = [
    { label: "Day 2", maxValue: 2 },
    { label: "Day 3", maxValue: 3 },
    { label: "Day 4", maxValue: 4 },
    { label: "Day 5", maxValue: 5 },
    { label: "Day 6", maxValue: 6 },
    { label: "Day 7", maxValue: 7 },
  ];
  const [bookingBike, setBookingBike] = useState({});
  const [bookingCar, setBookingCar] = useState({});

  const [walkinBike, setWalkinBike] = useState({});
  const [walkinCar, setWalkinCar] = useState({});

  const [saving, setSaving] = useState(false);
  const inputClass =
    "w-full rounded-lg border border-slate-700 bg-slate-950 px-3 py-2 text-center text-white placeholder-slate-500 focus:border-cyan-500 focus:outline-none transition";

  const thClass = "px-5 py-4 text-left text-slate-400 font-semibold";

  const tdClass = "px-5 py-4 border-t border-slate-800";
  const renderInput = (state, setState, key) => (
    <input
      type="number"
      min="0"
      value={state[key] || ""}
      onChange={(e) =>
        setState({
          ...state,
          [key]: Number(e.target.value),
        })
      }
      className={inputClass}
    />
  );
  const loadTariffs = async () => {
    try {
      const res = await api.get(`/tariffs/${id}`);

      const bookingBikeData = {};
      const bookingCarData = {};
      const walkinBikeData = {};
      const walkinCarData = {};

      res.data.forEach((tariff) => {
        const key =
          tariff.slabType === "DAILY"
            ? `DAY_${tariff.maxValue}`
            : tariff.maxValue;

        if (
          tariff.bookingType === "BOOKING" &&
          tariff.vehicleType === "TWO_WHEELER"
        ) {
          bookingBikeData[key] = tariff.price;
        }

        if (
          tariff.bookingType === "BOOKING" &&
          tariff.vehicleType === "FOUR_WHEELER"
        ) {
          bookingCarData[key] = tariff.price;
        }

        if (
          tariff.bookingType === "WALKIN" &&
          tariff.vehicleType === "TWO_WHEELER"
        ) {
          walkinBikeData[key] = tariff.price;
        }

        if (
          tariff.bookingType === "WALKIN" &&
          tariff.vehicleType === "FOUR_WHEELER"
        ) {
          walkinCarData[key] = tariff.price;
        }
      });

      setBookingBike(bookingBikeData);
      setBookingCar(bookingCarData);
      setWalkinBike(walkinBikeData);
      setWalkinCar(walkinCarData);
    } catch (err) {
      console.error(err);
      alert("Failed to load tariffs.");
    }
  };
  useEffect(() => {
    loadTariffs();
  }, [id]);

  const saveTariffs = async () => {
    if (saving) return;

    setSaving(true);

    try {
      const tariffs = [];

      // Booking Hourly
      HOURLY_SLABS.forEach((slab) => {
        if (bookingBike[slab.maxValue] != null) {
          tariffs.push({
            parkingId: id,
            bookingType: "BOOKING",
            vehicleType: "TWO_WHEELER",
            slabType: "HOURLY",
            maxValue: slab.maxValue,
            price: bookingBike[slab.maxValue],
          });
        }

        if (bookingCar[slab.maxValue] != null) {
          tariffs.push({
            parkingId: id,
            bookingType: "BOOKING",
            vehicleType: "FOUR_WHEELER",
            slabType: "HOURLY",
            maxValue: slab.maxValue,
            price: bookingCar[slab.maxValue],
          });
        }
      });

      // Booking Daily
      DAILY_SLABS.forEach((slab) => {
        if (bookingBike[`DAY_${slab.maxValue}`] != null) {
          tariffs.push({
            parkingId: id,
            bookingType: "BOOKING",
            vehicleType: "TWO_WHEELER",
            slabType: "DAILY",
            maxValue: slab.maxValue,
            price: bookingBike[`DAY_${slab.maxValue}`],
          });
        }

        if (bookingCar[`DAY_${slab.maxValue}`] != null) {
          tariffs.push({
            parkingId: id,
            bookingType: "BOOKING",
            vehicleType: "FOUR_WHEELER",
            slabType: "DAILY",
            maxValue: slab.maxValue,
            price: bookingCar[`DAY_${slab.maxValue}`],
          });
        }
      });

      // Walk-in Hourly
      HOURLY_SLABS.forEach((slab) => {
        if (walkinBike[slab.maxValue] != null) {
          tariffs.push({
            parkingId: id,
            bookingType: "WALKIN",
            vehicleType: "TWO_WHEELER",
            slabType: "HOURLY",
            maxValue: slab.maxValue,
            price: walkinBike[slab.maxValue],
          });
        }

        if (walkinCar[slab.maxValue] != null) {
          tariffs.push({
            parkingId: id,
            bookingType: "WALKIN",
            vehicleType: "FOUR_WHEELER",
            slabType: "HOURLY",
            maxValue: slab.maxValue,
            price: walkinCar[slab.maxValue],
          });
        }
      });

      // Walk-in Daily
      DAILY_SLABS.forEach((slab) => {
        if (walkinBike[`DAY_${slab.maxValue}`] != null) {
          tariffs.push({
            parkingId: id,
            bookingType: "WALKIN",
            vehicleType: "TWO_WHEELER",
            slabType: "DAILY",
            maxValue: slab.maxValue,
            price: walkinBike[`DAY_${slab.maxValue}`],
          });
        }

        if (walkinCar[`DAY_${slab.maxValue}`] != null) {
          tariffs.push({
            parkingId: id,
            bookingType: "WALKIN",
            vehicleType: "FOUR_WHEELER",
            slabType: "DAILY",
            maxValue: slab.maxValue,
            price: walkinCar[`DAY_${slab.maxValue}`],
          });
        }
      });

      await api.post("/tariffs/bulk", tariffs);

      alert("Tariffs saved successfully");
    } catch (err) {
      console.error(err);
      alert("Failed to save tariffs.");
    } finally {
      setSaving(false);
    }
  };

  return (
    <AdminLayout>
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-extrabold text-white">
          Tariff Management
        </h1>

        <p className="text-slate-400 mt-2">
          Configure booking and walk-in tariffs for this parking location.
        </p>
      </div>

      <div className="space-y-8">
        {/* Booking Hourly */}
        <div className="rounded-3xl bg-slate-900 border border-slate-800 shadow-lg overflow-hidden">
          <div className="flex items-center gap-3 px-6 py-5 border-b border-slate-800">
            <Clock className="text-cyan-400" size={22} />

            <div>
              <h2 className="text-xl font-bold text-white">
                Booking Hourly Tariffs
              </h2>

              <p className="text-sm text-slate-400">
                Prices for advance hourly bookings
              </p>
            </div>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-slate-950">
                <tr>
                  <th className={thClass}>Duration</th>

                  <th className={thClass}>
                    <div className="flex items-center gap-2">
                      <Bike size={16} />
                      Bike
                    </div>
                  </th>

                  <th className={thClass}>
                    <div className="flex items-center gap-2">
                      <Car size={16} />
                      Car
                    </div>
                  </th>
                </tr>
              </thead>

              <tbody>
                {HOURLY_SLABS.map((slab) => (
                  <tr key={slab.maxValue} className="hover:bg-slate-800/40">
                    <td className={tdClass}>{slab.label}</td>

                    <td className={tdClass}>
                      {renderInput(bookingBike, setBookingBike, slab.maxValue)}
                    </td>

                    <td className={tdClass}>
                      {renderInput(bookingCar, setBookingCar, slab.maxValue)}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
        {/* Booking Daily */}
        <div className="rounded-3xl bg-slate-900 border border-slate-800 shadow-lg overflow-hidden">
          <div className="flex items-center gap-3 px-6 py-5 border-b border-slate-800">
            <CalendarDays className="text-emerald-400" size={22} />

            <div>
              <h2 className="text-xl font-bold text-white">
                Booking Daily Tariffs
              </h2>

              <p className="text-sm text-slate-400">
                Prices for multi-day advance bookings
              </p>
            </div>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-slate-950">
                <tr>
                  <th className={thClass}>Duration</th>

                  <th className={thClass}>
                    <div className="flex items-center gap-2">
                      <Bike size={16} />
                      Bike
                    </div>
                  </th>

                  <th className={thClass}>
                    <div className="flex items-center gap-2">
                      <Car size={16} />
                      Car
                    </div>
                  </th>
                </tr>
              </thead>

              <tbody>
                {DAILY_SLABS.map((slab) => (
                  <tr key={slab.maxValue} className="hover:bg-slate-800/40">
                    <td className={tdClass}>{slab.label}</td>

                    <td className={tdClass}>
                      {renderInput(
                        bookingBike,
                        setBookingBike,
                        `DAY_${slab.maxValue}`,
                      )}
                    </td>

                    <td className={tdClass}>
                      {renderInput(
                        bookingCar,
                        setBookingCar,
                        `DAY_${slab.maxValue}`,
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
        {/* Walk-in Hourly */}
        <div className="rounded-3xl bg-slate-900 border border-slate-800 shadow-lg overflow-hidden">
          <div className="flex items-center gap-3 px-6 py-5 border-b border-slate-800">
            <Clock className="text-amber-400" size={22} />

            <div>
              <h2 className="text-xl font-bold text-white">
                Walk-in Hourly Tariffs
              </h2>

              <p className="text-sm text-slate-400">
                Prices for hourly walk-in parking
              </p>
            </div>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-slate-950">
                <tr>
                  <th className={thClass}>Duration</th>

                  <th className={thClass}>
                    <div className="flex items-center gap-2">
                      <Bike size={16} />
                      Bike
                    </div>
                  </th>

                  <th className={thClass}>
                    <div className="flex items-center gap-2">
                      <Car size={16} />
                      Car
                    </div>
                  </th>
                </tr>
              </thead>

              <tbody>
                {HOURLY_SLABS.map((slab) => (
                  <tr key={slab.maxValue} className="hover:bg-slate-800/40">
                    <td className={tdClass}>{slab.label}</td>

                    <td className={tdClass}>
                      {renderInput(walkinBike, setWalkinBike, slab.maxValue)}
                    </td>

                    <td className={tdClass}>
                      {renderInput(walkinCar, setWalkinCar, slab.maxValue)}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
        {/* Walk-in Daily */}
        <div className="rounded-3xl bg-slate-900 border border-slate-800 shadow-lg overflow-hidden">
          <div className="flex items-center gap-3 px-6 py-5 border-b border-slate-800">
            <CalendarDays className="text-pink-400" size={22} />

            <div>
              <h2 className="text-xl font-bold text-white">
                Walk-in Daily Tariffs
              </h2>

              <p className="text-sm text-slate-400">
                Prices for multi-day walk-in parking
              </p>
            </div>
          </div>

          <div className="overflow-x-auto">
            <table className="w-full">
              <thead className="bg-slate-950">
                <tr>
                  <th className={thClass}>Duration</th>

                  <th className={thClass}>
                    <div className="flex items-center gap-2">
                      <Bike size={16} />
                      Bike
                    </div>
                  </th>

                  <th className={thClass}>
                    <div className="flex items-center gap-2">
                      <Car size={16} />
                      Car
                    </div>
                  </th>
                </tr>
              </thead>

              <tbody>
                {DAILY_SLABS.map((slab) => (
                  <tr key={slab.maxValue} className="hover:bg-slate-800/40">
                    <td className={tdClass}>{slab.label}</td>

                    <td className={tdClass}>
                      {renderInput(
                        walkinBike,
                        setWalkinBike,
                        `DAY_${slab.maxValue}`,
                      )}
                    </td>

                    <td className={tdClass}>
                      {renderInput(
                        walkinCar,
                        setWalkinCar,
                        `DAY_${slab.maxValue}`,
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
        {/* Save Button */}
        <div className="flex justify-end pt-2">
          <button
            onClick={saveTariffs}
            disabled={saving}
            className={`inline-flex items-center gap-3 rounded-2xl px-8 py-4 font-bold text-white transition-all duration-200 ${
              saving
                ? "bg-slate-700 cursor-not-allowed"
                : "bg-cyan-600 hover:bg-cyan-500 hover:scale-[1.02] shadow-lg shadow-cyan-600/20"
            }`}
          >
            <Save size={20} />

            {saving ? "Saving Tariffs..." : "Save Tariffs"}
          </button>
        </div>
      </div>
    </AdminLayout>
  );
}
