import { useState } from "react";
import { MapPin, Car, IndianRupee, ImagePlus, Save, X } from "lucide-react";
import { useNavigate } from "react-router-dom";
import AdminLayout from "../layouts/AdminLayout";
import api from "../services/api";

export default function AddParking() {
  const navigate = useNavigate();

  function formatDate(date) {
    return date.toISOString().split("T")[0];
  }

  const today = new Date();

  const defaultEnd = new Date();
  defaultEnd.setDate(defaultEnd.getDate() + 30);

  const [parking, setParking] = useState({
    name: "",
    location: "",
    latitude: "",
    longitude: "",

    twoWheelerCapacity: "",
    fourWheelerCapacity: "",

    bookingCapacityCars: "",
    bookingCapacityBikes: "",

    bikeHourlyRate: 10,
    carHourlyRate: 20,

    bikeAssuranceDeposit: 50,
    carAssuranceDeposit: 100,

    bookingWindowStart: formatDate(today),
    bookingWindowEnd: formatDate(defaultEnd),
  });

  const [imageFile, setImageFile] = useState(null);
  const [saving, setSaving] = useState(false);
  const inputClass =
    "w-full rounded-xl bg-slate-950 border border-slate-800 px-4 py-3 text-white placeholder-slate-500 focus:border-cyan-500 focus:outline-none transition";

  const labelClass = "block mb-2 text-sm font-semibold text-slate-400";

  const saveParking = async (e) => {
    e.preventDefault();

    if (!parking.name.trim()) {
      alert("Please enter parking name");
      return;
    }

    if (!parking.location.trim()) {
      alert("Please enter parking location");
      return;
    }

    if (!parking.latitude) {
      alert("Please enter latitude");
      return;
    }

    if (!parking.longitude) {
      alert("Please enter longitude");
      return;
    }

    if (parking.twoWheelerCapacity <= 0) {
      alert("Invalid bike capacity");
      return;
    }

    if (parking.fourWheelerCapacity <= 0) {
      alert("Invalid car capacity");
      return;
    }

    if (parking.bookingCapacityBikes > parking.twoWheelerCapacity) {
      alert("Bike booking capacity cannot exceed total capacity");
      return;
    }

    if (parking.bookingCapacityCars > parking.fourWheelerCapacity) {
      alert("Car booking capacity cannot exceed total capacity");
      return;
    }

    if (!parking.bookingWindowStart) {
      alert("Please select booking start date");
      return;
    }

    if (!parking.bookingWindowEnd) {
      alert("Please select booking end date");
      return;
    }

    if (
      new Date(parking.bookingWindowEnd) < new Date(parking.bookingWindowStart)
    ) {
      alert("Booking end date cannot be before booking start date");
      return;
    }

    setSaving(true);

    try {
      const token = localStorage.getItem("accessToken");

      let imageUrl = "";

      if (imageFile) {
        const formData = new FormData();

        formData.append("file", imageFile);

        const uploadResponse = await api.post("/parking/upload", formData, {
          headers: {
            Authorization: `Bearer ${token}`,
            "Content-Type": "multipart/form-data",
          },
        });

        imageUrl = uploadResponse.data;
      }

      await api.post(
        "/parking",
        {
          ...parking,

          imageUrl,

          twoWheelerAvailable: parking.twoWheelerCapacity,

          fourWheelerAvailable: parking.fourWheelerCapacity,
        },
        {
          headers: {
            Authorization: `Bearer ${token}`,
          },
        },
      );

      alert("Parking Added");

      navigate("/parkings");
    } catch (err) {
      console.error(err);
      alert("Failed to add parking");
    } finally {
      setSaving(false);
    }
  };

  return (
    <AdminLayout>
      {/* Header */}
      <div className="mb-8">
        <h1 className="text-3xl font-extrabold text-white">Add Parking</h1>

        <p className="text-slate-400 mt-2">
          Create and configure a new parking facility.
        </p>
      </div>

      <form onSubmit={saveParking}>
        <div className="space-y-8">
          {/* Basic Information */}

          <div className="bg-slate-900 border border-slate-800 rounded-3xl p-8 shadow-lg">
            <div className="flex items-center gap-3 mb-6">
              <MapPin className="text-cyan-400" size={22} />
              <h2 className="text-xl font-bold text-white">
                Basic Information
              </h2>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label className={labelClass}>Parking Name</label>

                <input
                  className={inputClass}
                  placeholder="Enter parking name"
                  value={parking.name}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      name: e.target.value,
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Location</label>

                <input
                  className={inputClass}
                  placeholder="Enter location"
                  value={parking.location}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      location: e.target.value,
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Latitude</label>

                <input
                  className={inputClass}
                  type="number"
                  step="0.000001"
                  placeholder="Latitude"
                  value={parking.latitude}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      latitude: e.target.value,
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Longitude</label>

                <input
                  className={inputClass}
                  type="number"
                  step="0.000001"
                  placeholder="Longitude"
                  value={parking.longitude}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      longitude: e.target.value,
                    })
                  }
                />
              </div>
            </div>
          </div>

          {/* Capacity */}

          <div className="bg-slate-900 border border-slate-800 rounded-3xl p-8 shadow-lg">
            <div className="flex items-center gap-3 mb-6">
              <Car className="text-cyan-400" size={22} />

              <h2 className="text-xl font-bold text-white">Capacity</h2>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label className={labelClass}>Two Wheeler Capacity</label>

                <input
                  className={inputClass}
                  type="number"
                  placeholder="Total bike slots"
                  value={parking.twoWheelerCapacity}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      twoWheelerCapacity: Number(e.target.value),
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Four Wheeler Capacity</label>

                <input
                  className={inputClass}
                  type="number"
                  placeholder="Total car slots"
                  value={parking.fourWheelerCapacity}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      fourWheelerCapacity: Number(e.target.value),
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Booking Capacity (Cars)</label>

                <input
                  className={inputClass}
                  type="number"
                  placeholder="Reserved booking slots"
                  value={parking.bookingCapacityCars}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      bookingCapacityCars: Number(e.target.value),
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Booking Capacity (Bikes)</label>

                <input
                  className={inputClass}
                  type="number"
                  placeholder="Reserved booking slots"
                  value={parking.bookingCapacityBikes}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      bookingCapacityBikes: Number(e.target.value),
                    })
                  }
                />
              </div>
            </div>
          </div>

          {/* Assurance Deposits */}

          <div className="bg-slate-900 border border-slate-800 rounded-3xl p-8 shadow-lg">
            <div className="flex items-center gap-3 mb-6">
              <IndianRupee className="text-yellow-400" size={22} />

              <h2 className="text-xl font-bold text-white">
                Assurance Deposits
              </h2>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label className={labelClass}>Bike Assurance Deposit</label>

                <input
                  className={inputClass}
                  type="number"
                  placeholder="₹ Deposit"
                  value={parking.bikeAssuranceDeposit}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      bikeAssuranceDeposit: Number(e.target.value),
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Car Assurance Deposit</label>

                <input
                  className={inputClass}
                  type="number"
                  placeholder="₹ Deposit"
                  value={parking.carAssuranceDeposit}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      carAssuranceDeposit: Number(e.target.value),
                    })
                  }
                />
              </div>
            </div>
          </div>

          {/* Booking Window */}

          <div className="bg-slate-900 border border-slate-800 rounded-3xl p-8 shadow-lg">
            <div className="flex items-center gap-3 mb-6">
              <MapPin className="text-blue-400" size={22} />

              <h2 className="text-xl font-bold text-white">Booking Window</h2>
            </div>

            <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
              <div>
                <label className={labelClass}>Booking Start Date</label>

                <input
                  className={inputClass}
                  type="date"
                  value={parking.bookingWindowStart}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      bookingWindowStart: e.target.value,
                    })
                  }
                />
              </div>

              <div>
                <label className={labelClass}>Booking End Date</label>

                <input
                  className={inputClass}
                  type="date"
                  value={parking.bookingWindowEnd}
                  onChange={(e) =>
                    setParking({
                      ...parking,
                      bookingWindowEnd: e.target.value,
                    })
                  }
                />
              </div>
            </div>

            <p className="mt-5 text-sm text-slate-500">
              Users can book parking only within this date range.
            </p>
          </div>
          {/* Parking Image */}

          <div className="bg-slate-900 border border-slate-800 rounded-3xl p-8 shadow-lg">
            <div className="flex items-center gap-3 mb-6">
              <ImagePlus className="text-pink-400" size={22} />

              <h2 className="text-xl font-bold text-white">Parking Image</h2>
            </div>

            <label
              htmlFor="parking-image"
              className="flex flex-col items-center justify-center w-full h-56 border-2 border-dashed border-slate-700 rounded-2xl bg-slate-950 cursor-pointer hover:border-cyan-500 hover:bg-slate-900 transition"
            >
              <ImagePlus size={48} className="text-slate-500 mb-4" />

              <p className="text-slate-300 font-semibold">
                Click to upload parking image
              </p>

              <p className="text-slate-500 text-sm mt-2">JPG, PNG or WEBP</p>

              {imageFile && (
                <div className="mt-6 flex flex-col items-center">
                  <img
                    src={URL.createObjectURL(imageFile)}
                    alt=""
                    className="w-72 h-44 rounded-xl object-cover border border-slate-700"
                  />

                  <p className="text-cyan-400 mt-3">{imageFile.name}</p>
                </div>
              )}
            </label>

            <input
              id="parking-image"
              type="file"
              accept="image/*"
              className="hidden"
              onChange={(e) => {
                const file = e.target.files[0];

                if (file && !file.type.startsWith("image/")) {
                  alert("Please upload an image.");
                  return;
                }

                setImageFile(file);
              }}
            />
          </div>

          {/* Action Buttons */}

          <div className="flex justify-end gap-4 pb-8">
            <button
              type="button"
              onClick={() => {
                if (window.confirm("Discard all changes?")) {
                  navigate("/parkings");
                }
              }}
              className="flex items-center gap-2 px-6 py-3 rounded-xl bg-slate-800 hover:bg-slate-700 text-white font-semibold transition"
            >
              <X size={18} />
              Cancel
            </button>

            <button
              type="submit"
              disabled={saving}
              className={`flex items-center gap-2 px-8 py-3 rounded-xl font-bold shadow-lg transition ${
                saving
                  ? "bg-slate-700 cursor-not-allowed"
                  : "bg-cyan-600 hover:bg-cyan-500"
              } text-white`}
            >
              <Save size={18} />
              {saving ? "Saving..." : "Save Parking"}
            </button>
          </div>
        </div>
      </form>
    </AdminLayout>
  );
}
