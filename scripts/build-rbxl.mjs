import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import * as rbxDom from "rbx-dom";

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const ROOT = path.resolve(__dirname, "..");

const Materials = rbxDom.reflection.enumItems("Material");
const NormalIds = rbxDom.reflection.enumItems("NormalId");
const SizingModes = rbxDom.reflection.enumItems("SurfaceGuiSizingMode");
const SurfaceTypes = rbxDom.reflection.enumItems("SurfaceType");

function readLuau(relPath) {
  return fs.readFileSync(path.join(ROOT, relPath), "utf8");
}

function makePart(name, size, pos, rgb, materialName = "SmoothPlastic", extraProps = {}, children = []) {
  const cf = rbxDom.types.cframeFromPosition(rbxDom.types.vector3(pos[0], pos[1], pos[2]));
  return {
    className: "Part",
    name,
    properties: {
      Anchored: { Bool: true },
      Size: { Vector3: size },
      CFrame: { CFrame: cf },
      Color: { Color3uint8: rgb },
      Material: { Enum: Materials[materialName] ?? Materials.SmoothPlastic },
      TopSurface: { Enum: SurfaceTypes.Smooth },
      BottomSurface: { Enum: SurfaceTypes.Smooth },
      ...extraProps,
    },
    children,
  };
}

function buildModuleTreeFromDir(dirPath) {
  const entries = fs.readdirSync(dirPath, { withFileTypes: true }).sort((a, b) => a.name.localeCompare(b.name));
  const children = [];

  for (const entry of entries) {
    const full = path.join(dirPath, entry.name);
    if (entry.isDirectory()) {
      children.push({
        className: "Folder",
        name: entry.name,
        children: buildModuleTreeFromDir(full),
      });
    } else if (entry.name.endsWith(".luau")) {
      const modName = entry.name.replace(/\.luau$/, "");
      children.push({
        className: "ModuleScript",
        name: modName,
        properties: {
          Source: { String: fs.readFileSync(full, "utf8") },
        },
      });
    }
  }

  return children;
}

function build3DRoomWorkspace() {
  // Уютная компьютерная комната 2010-х годов в 3D Workspace!
  // Центр комнаты: (0, 0, 0), стол с монитором Windows 7 у северной стены (Z = -9)
  const roomChildren = [
    // Деревянный паркетный пол
    makePart("BedroomFloor", [36, 1, 36], [0, -0.5, 0], [156, 114, 76], "WoodPlanks"),
    // Плинтус и ковёр под креслом
    makePart("CozyRug", [14, 0.12, 12], [0, 0.06, -3], [52, 92, 148], "Fabric"),
    // 4 стены комнаты и потолок с тёплой люстрой
    makePart("NorthWall", [36, 16, 1], [0, 8, -18], [218, 226, 238], "SmoothPlastic"),
    makePart("SouthWall", [36, 16, 1], [0, 8, 18], [218, 226, 238], "SmoothPlastic"),
    makePart("WestWall", [1, 16, 36], [-18, 8, 0], [208, 218, 232], "SmoothPlastic"),
    makePart("EastWall", [1, 16, 36], [18, 8, 0], [208, 218, 232], "SmoothPlastic"),
    makePart("Ceiling", [36, 1, 36], [0, 16.5, 0], [242, 244, 248], "SmoothPlastic"),
    makePart(
      "CeilingLamp",
      [3, 0.5, 3],
      [0, 15.8, -2],
      [255, 246, 214],
      "Neon",
      {},
      [
        {
          className: "PointLight",
          name: "RoomWarmLight",
          properties: {
            Brightness: { Float32: 1.8 },
            Range: { Float32: 42 },
            Color: { Color3: [1.0, 0.96, 0.88] },
          },
        },
      ]
    ),

    // Постер Subloxy Serf и окно на стене
    makePart("WindowGlass", [0.3, 6, 8], [-17.4, 8.5, -2], [135, 206, 250], "Neon"),
    makePart("PosterWin7", [5, 3.5, 0.2], [-8, 8.5, -17.3], [24, 118, 214], "SmoothPlastic"),
    makePart("PosterSubloxy", [4.5, 3.5, 0.2], [8.5, 8.5, -17.3], [242, 158, 36], "SmoothPlastic"),

    // Компьютерный стол
    makePart("DeskTop", [11, 0.5, 4.6], [0, 3.4, -12], [116, 78, 48], "Wood"),
    makePart("DeskLegLeft", [0.6, 3.4, 4.2], [-5.0, 1.7, -12], [72, 52, 36], "Wood"),
    makePart("DeskLegRight", [0.6, 3.4, 4.2], [5.0, 1.7, -12], [72, 52, 36], "Wood"),

    // Системный блок ПК с голубым светодиодом питания
    makePart("PCTower", [1.8, 3.6, 3.4], [3.6, 5.45, -12], [32, 36, 42], "Metal"),
    makePart("PCPowerLED", [0.25, 0.25, 0.1], [3.6, 6.6, -10.26], [58, 198, 255], "Neon"),

    // Клавиатура, коврик и мышь
    makePart("Keyboard", [3.4, 0.16, 1.2], [-0.4, 3.73, -10.8], [38, 42, 48], "SmoothPlastic"),
    makePart("MousePad", [1.6, 0.06, 1.4], [2.0, 3.68, -10.8], [22, 86, 158], "Fabric"),
    makePart("Mouse", [0.5, 0.22, 0.8], [2.0, 3.80, -10.8], [46, 50, 58], "SmoothPlastic"),

    // Колонки слева и справа от монитора
    makePart("SpeakerLeft", [0.8, 1.5, 0.8], [-3.5, 4.4, -12.6], [28, 30, 36], "SmoothPlastic"),
    makePart("SpeakerRight", [0.8, 1.5, 0.8], [2.1, 4.4, -12.6], [28, 30, 36], "SmoothPlastic"),

    // Подставка и рамка 24" монитора Windows 7
    makePart("MonitorStandBase", [1.8, 0.16, 1.4], [-0.7, 3.73, -12.8], [30, 34, 40], "Metal"),
    makePart("MonitorStandNeck", [0.45, 1.2, 0.35], [-0.7, 4.3, -12.9], [30, 34, 40], "Metal"),
    makePart("MonitorBezel", [5.2, 3.3, 0.28], [-0.7, 5.95, -12.8], [22, 24, 30], "SmoothPlastic"),

    // Сам светящийся экран монитора с SurfaceGui и ProximityPrompt!
    // Front (-Z) смотрит на север, поэтому используем Back (+Z), чтобы экран смотрел прямо на игрока!
    makePart(
      "Win7MonitorScreen",
      [4.85, 2.95, 0.08],
      [-0.7, 5.95, -12.63],
      [24, 128, 218],
      "SmoothPlastic",
      {},
      [
        {
          className: "ProximityPrompt",
          name: "UseWindows7PCPrompt",
          properties: {
            ActionText: { String: "Открыть Windows 7" },
            ObjectText: { String: "Компьютер Windows 7 Максимальная" },
            MaxActivationDistance: { Float32: 14 },
            HoldDuration: { Float32: 0 },
          },
        },
        {
          className: "SurfaceGui",
          name: "MonitorSurfaceGui",
          properties: {
            Face: { Enum: NormalIds.Back },
            SizingMode: { Enum: SizingModes.PixelsPerStud },
            PixelsPerStud: { Float32: 48 },
          },
          children: [
            {
              className: "Frame",
              name: "Bg",
              properties: {
                Size: { UDim2: [[1, 0], [1, 0]] },
                BackgroundColor3: { Color3: [0.07, 0.38, 0.74] },
                BorderSizePixel: { Int32: 0 },
              },
              children: [
                {
                  className: "TextLabel",
                  name: "Status",
                  properties: {
                    Size: { UDim2: [[1, -16], [1, -16]] },
                    BackgroundTransparency: { Float32: 1 },
                    Text: { String: "Windows 7 Максимальная\nНажмите [E], чтобы сесть за ПК!" },
                    TextColor3: { Color3: [1, 1, 1] },
                    TextScaled: { Bool: true },
                  },
                },
              ],
            },
          ],
        },
      ]
    ),
  ];

  // Компьютерное кресло (Seat) перед столом
  const chairCf = rbxDom.types.cframeFromPosition(rbxDom.types.vector3(-0.7, 1.9, -7.8));
  roomChildren.push({
    className: "Seat",
    name: "PCChairSeat",
    properties: {
      Anchored: { Bool: true },
      Size: { Vector3: [2.4, 0.5, 2.4] },
      CFrame: { CFrame: chairCf },
      Color: { Color3uint8: [36, 40, 48] },
      Material: { Enum: Materials.Fabric },
    },
  });
  roomChildren.push(makePart("ChairBackrest", [2.4, 2.8, 0.4], [-0.7, 3.4, -6.7], [36, 40, 48], "Fabric"));
  roomChildren.push(makePart("ChairBase", [0.5, 1.7, 0.5], [-0.7, 0.85, -7.8], [60, 64, 72], "Metal"));

  // Точка появления игрока прямо в комнате перед компьютерным столом
  const spawnCf = rbxDom.types.cframeFromPosition(rbxDom.types.vector3(0, 0.55, -1.5));
  roomChildren.push({
    className: "SpawnLocation",
    name: "SpawnLocation",
    properties: {
      Anchored: { Bool: true },
      Size: { Vector3: [6, 0.2, 6] },
      CFrame: { CFrame: spawnCf },
      Color: { Color3uint8: [68, 128, 196] },
      Transparency: { Float32: 0.65 },
      Neutral: { Bool: true },
      Duration: { Int32: 0 },
    },
  });

  return {
    className: "Workspace",
    name: "Workspace",
    children: [
      {
        className: "Model",
        name: "ComputerBedroom2010",
        children: roomChildren,
      },
    ],
  };
}

export function buildPlaceFiles() {
  const sharedModules = buildModuleTreeFromDir(path.join(ROOT, "src/shared"));
  const serverScript = readLuau("src/server/Win7Server.server.luau");
  const clientScript = readLuau("src/client/Win7Client.client.luau");

  const dataModelSpec = {
    className: "DataModel",
    name: "Windows 7 Simulator",
    children: [
      build3DRoomWorkspace(),
      {
        className: "Players",
        name: "Players",
      },
      {
        className: "Lighting",
        name: "Lighting",
        properties: {
          Brightness: { Float32: 2.0 },
          ClockTime: { Float32: 16.5 },
          Ambient: { Color3: [0.42, 0.45, 0.52] },
          OutdoorAmbient: { Color3: [0.5, 0.54, 0.62] },
        },
      },
      {
        className: "ReplicatedStorage",
        name: "ReplicatedStorage",
        children: [
          {
            className: "Folder",
            name: "Win7Sim",
            children: sharedModules,
          },
        ],
      },
      {
        className: "ServerScriptService",
        name: "ServerScriptService",
        children: [
          {
            className: "Script",
            name: "Win7Server",
            properties: {
              Source: { String: serverScript },
            },
          },
        ],
      },
      {
        className: "StarterGui",
        name: "StarterGui",
      },
      {
        className: "StarterPack",
        name: "StarterPack",
      },
      {
        className: "StarterPlayer",
        name: "StarterPlayer",
        children: [
          {
            className: "StarterPlayerScripts",
            name: "StarterPlayerScripts",
            children: [
              {
                className: "LocalScript",
                name: "Win7Client",
                properties: {
                  Source: { String: clientScript },
                },
              },
            ],
          },
          {
            className: "StarterCharacterScripts",
            name: "StarterCharacterScripts",
          },
        ],
      },
      {
        className: "SoundService",
        name: "SoundService",
      },
    ],
  };

  const dom = rbxDom.createDom(dataModelSpec);
  const ioOpts = { includeRoot: false, propertyBehavior: "errorOnUnknown" };

  const rbxlBuf = dom.toBinary(ioOpts);
  const rbxlxBuf = dom.toXml(ioOpts);

  const rbxlPath = path.join(ROOT, "Windows7Simulator.rbxl");
  const rbxlxPath = path.join(ROOT, "Windows7Simulator.rbxlx");

  fs.writeFileSync(rbxlPath, rbxlBuf);
  fs.writeFileSync(rbxlxPath, rbxlxBuf);

  return {
    rbxlPath,
    rbxlxPath,
    rbxlBytes: rbxlBuf.length,
    rbxlxBytes: rbxlxBuf.length,
    instanceCount: dom.instanceCount,
  };
}

if (import.meta.url === `file://${process.argv[1]}`) {
  const info = buildPlaceFiles();
  console.log(
    `Built Windows7Simulator.rbxl (${(info.rbxlBytes / 1024).toFixed(1)} KB) and Windows7Simulator.rbxlx (${(info.rbxlxBytes / 1024).toFixed(1)} KB) with ${info.instanceCount} Roblox instances!`
  );
}
