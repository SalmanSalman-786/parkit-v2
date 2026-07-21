import { useState } from "react";
import { User, Lock, LogIn } from "lucide-react";
import api from "../services/api";

export default function Login() {
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");

  const login = async () => {
    try {
      const response = await api.post("/auth/admin/login", {
        username,
        password,
      });

      localStorage.setItem(
        "accessToken",
        response.data.accessToken
      );

      localStorage.setItem(
        "refreshToken",
        response.data.refreshToken
      );

      localStorage.setItem(
        "role",
        response.data.role
      );

      window.location.href = "/dashboard";
    } catch (err) {
      const message =
        err.response?.data?.message ||
        err.response?.data ||
        "Login Failed";

      alert(message);

      console.error(err);
    }
  };

  return (
    <div className="min-h-screen bg-slate-950 flex items-center justify-center px-6">

      <div className="w-full max-w-md">

        <div className="bg-slate-900 border border-slate-800 rounded-3xl shadow-2xl p-10">

          <div className="text-center mb-10">

            <div className="w-20 h-20 mx-auto rounded-2xl bg-cyan-500/10 flex items-center justify-center mb-5">
              <LogIn className="text-cyan-400" size={36} />
            </div>

            <h1 className="text-3xl font-bold text-white">
              ParkIt Admin
            </h1>

            <p className="text-slate-400 mt-2">
              Sign in to continue
            </p>

          </div>

          <div className="space-y-6">

            <div>

              <label className="block text-sm text-slate-400 mb-2">
                Username
              </label>

              <div className="relative">

                <User
                  className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-500"
                  size={18}
                />

                <input
                  type="text"
                  placeholder="Enter username"
                  value={username}
                  onChange={(e) => setUsername(e.target.value)}
                  className="w-full bg-slate-950 border border-slate-800 rounded-xl pl-11 pr-4 py-3 text-white placeholder-slate-500 focus:outline-none focus:border-cyan-500 transition"
                />

              </div>

            </div>

            <div>

              <label className="block text-sm text-slate-400 mb-2">
                Password
              </label>

              <div className="relative">

                <Lock
                  className="absolute left-4 top-1/2 -translate-y-1/2 text-slate-500"
                  size={18}
                />

                <input
                  type="password"
                  placeholder="Enter password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  className="w-full bg-slate-950 border border-slate-800 rounded-xl pl-11 pr-4 py-3 text-white placeholder-slate-500 focus:outline-none focus:border-cyan-500 transition"
                />

              </div>

            </div>

            <button
              onClick={login}
              className="w-full bg-cyan-600 hover:bg-cyan-500 transition rounded-xl py-3 font-semibold text-white flex items-center justify-center gap-2"
            >
              <LogIn size={18} />
              Login
            </button>

          </div>

        </div>

      </div>

    </div>
  );
}