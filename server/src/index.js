
import express from "express";
import cors from "cors";
import path from "path";
import { fileURLToPath } from "url";
import { PrismaClient } from "@prisma/client";
import dotenv from "dotenv";
dotenv.config();

const prisma = new PrismaClient();
const app = express();
app.use(cors());
app.use(express.json());

const PORT = process.env.PORT || 3001;
const __dirname = path.dirname(fileURLToPath(import.meta.url));

// Serve static media (HLS + imagens)
app.use("/media", express.static(path.join(__dirname, "../media")));

// API: listagem de títulos
app.get("/api/titles", async (req, res) => {
  const titles = await prisma.title.findMany({ orderBy: { id: "desc" } });
  res.json(titles);
});

// API: detalhe de um título
app.get("/api/titles/:id", async (req, res) => {
  const id = Number(req.params.id);
  const t = await prisma.title.findUnique({ where: { id } });
  if (!t) return res.status(404).json({ error: "not found" });
  res.json(t);
});

// DEV ONLY: seed simples (registra um item no catálogo)
app.post("/api/dev/seed", async (req, res) => {
  const item = await prisma.title.create({
    data: {
      name: "Filme Exemplo",
      description: "Conteúdo local em HLS gerado com FFmpeg.",
      coverUrl: "/media/capas/exemplo.jpg",
      hlsPath: "/media/movies/exemplo/master.m3u8",
      duration: 5400
    }
  });
  res.json(item);
});

app.listen(PORT, () => {
  console.log(`API rodando em http://localhost:${PORT}`);
  console.log(`Sirvo HLS estático em http://localhost:${PORT}/media`);
});
