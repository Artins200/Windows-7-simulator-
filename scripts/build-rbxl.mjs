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
  // Проработанная 3D-комната компьютерного мастера 2010 года
  const roomChildren = [
    // Дубовый паркет и плинтусы по периметру
    makePart("BedroomFloor", [38, 1, 38], [0, -0.5, 0], [148, 106, 68], "WoodPlanks"),
    makePart("BaseboardNorth", [38, 0.45, 0.25], [0, 0.22, -18.35], [88, 58, 36], "Wood"),
    makePart("BaseboardSouth", [38, 0.45, 0.25], [0, 0.22, 18.35], [88, 58, 36], "Wood"),
    makePart("BaseboardWest", [0.25, 0.45, 38], [-18.35, 0.22, 0], [88, 58, 36], "Wood"),
    makePart("BaseboardEast", [0.25, 0.45, 38], [18.35, 0.22, 0], [88, 58, 36], "Wood"),

    // Мягкий ковёр в центре комнаты
    makePart("CozyRugOuter", [16, 0.08, 13], [0, 0.04, -3.5], [34, 68, 118], "Fabric"),
    makePart("CozyRugInner", [14.4, 0.1, 11.4], [0, 0.06, -3.5], [48, 94, 156], "Fabric"),

    // Стены и потолок с потолочным карнизом
    makePart("NorthWall", [38, 16, 1], [0, 8, -18.8], [214, 224, 238], "SmoothPlastic"),
    makePart("SouthWall", [38, 16, 1], [0, 8, 18.8], [214, 224, 238], "SmoothPlastic"),
    makePart("WestWall", [1, 16, 38], [-18.8, 8, 0], [204, 216, 232], "SmoothPlastic"),
    makePart("EastWall", [1, 16, 38], [18.8, 8, 0], [204, 216, 232], "SmoothPlastic"),
    makePart("Ceiling", [38, 1, 38], [0, 16.5, 0], [242, 245, 250], "SmoothPlastic"),

    // Главная потолочная люстра с мягким тёплым светом
    makePart("CeilingFixture", [3.6, 0.28, 3.6], [0, 15.9, -2], [62, 68, 78], "Metal"),
    makePart(
      "CeilingLamp",
      [3.0, 0.35, 3.0],
      [0, 15.65, -2],
      [255, 244, 214],
      "Neon",
      {},
      [
        {
          className: "PointLight",
          name: "RoomWarmLight",
          properties: {
            Brightness: { Float32: 1.75 },
            Range: { Float32: 44 },
            Color: { Color3: [1.0, 0.95, 0.86] },
          },
        },
      ]
    ),

    // Окно с рамой и вечерним небом Новосибирска
    makePart("WindowFrame", [0.45, 7.2, 9.2], [-18.2, 8.6, -2.5], [238, 242, 248], "SmoothPlastic"),
    makePart("WindowGlass", [0.25, 6.4, 8.4], [-18.1, 8.6, -2.5], [76, 154, 232], "Neon"),
    makePart("WindowMullionV", [0.5, 6.5, 0.25], [-18.05, 8.6, -2.5], [238, 242, 248], "SmoothPlastic"),
    makePart("WindowSill", [1.1, 0.3, 9.8], [-17.8, 4.95, -2.5], [242, 245, 250], "SmoothPlastic"),

    // Стеллаж мастера с DVD-боксами Windows 7 Ultimate и комплектующими
    makePart("BookshelfBack", [5.4, 9.2, 0.3], [13.5, 4.6, -17.9], [98, 66, 42], "Wood"),
    makePart("BookshelfSideL", [0.3, 9.2, 1.8], [10.95, 4.6, -17.15], [98, 66, 42], "Wood"),
    makePart("BookshelfSideR", [0.3, 9.2, 1.8], [16.05, 4.6, -17.15], [98, 66, 42], "Wood"),
    makePart("Shelf1", [5.1, 0.25, 1.7], [13.5, 2.6, -17.15], [116, 78, 48], "Wood"),
    makePart("Shelf2", [5.1, 0.25, 1.7], [13.5, 5.4, -17.15], [116, 78, 48], "Wood"),
    makePart("Shelf3", [5.1, 0.25, 1.7], [13.5, 8.2, -17.15], [116, 78, 48], "Wood"),
    makePart("Win7RetailBox", [0.55, 1.35, 1.0], [12.1, 6.2, -17.0], [18, 118, 214], "SmoothPlastic"),
    makePart("KasperRetailBox", [0.55, 1.35, 1.0], [12.85, 6.2, -17.0], [18, 146, 98], "SmoothPlastic"),
    makePart("GPUBoxRadeon", [1.8, 1.2, 1.1], [14.6, 6.12, -17.0], [188, 38, 38], "SmoothPlastic"),

    // Настенные постеры в рамках (Windows 7 Aero и Subloxy Serf)
    makePart("PosterWin7Frame", [5.6, 3.8, 0.16], [-7.8, 8.8, -18.2], [32, 38, 48], "Metal"),
    makePart("PosterWin7", [5.2, 3.4, 0.22], [-7.8, 8.8, -18.15], [22, 118, 216], "SmoothPlastic"),
    makePart("PosterSubloxyFrame", [4.8, 3.8, 0.16], [5.8, 8.8, -18.2], [32, 38, 48], "Metal"),
    makePart("PosterSubloxy", [4.4, 3.4, 0.22], [5.8, 8.8, -18.15], [238, 148, 34], "SmoothPlastic"),

    // Широкий рабочий стол компьютерного техника с тумбой и полкой
    makePart("DeskTop", [12.6, 0.48, 5.0], [0, 3.45, -12.4], [118, 80, 48], "Wood"),
    makePart("DeskBackModesty", [12.0, 2.2, 0.25], [0, 2.2, -14.6], [88, 58, 36], "Wood"),
    makePart("DeskLegLeft", [0.65, 3.4, 4.6], [-5.8, 1.7, -12.4], [68, 48, 32], "Wood"),
    makePart("DeskCabinetRight", [2.8, 3.35, 4.6], [4.7, 1.68, -12.4], [84, 56, 36], "Wood"),
    makePart("CabinetDrawer1", [2.4, 0.9, 0.12], [4.7, 2.65, -10.05], [108, 72, 44], "Wood"),
    makePart("CabinetDrawer2", [2.4, 0.9, 0.12], [4.7, 1.55, -10.05], [108, 72, 44], "Wood"),

    // Настольная лампа Aero с голубоватым отсветом на стол
    makePart("DeskLampBase", [0.9, 0.14, 0.9], [-4.9, 3.76, -13.4], [42, 46, 56], "Metal"),
    makePart("DeskLampArm", [0.16, 1.85, 0.16], [-4.9, 4.7, -13.4], [64, 70, 82], "Metal"),
    makePart(
      "DeskLampBulb",
      [1.1, 0.24, 0.65],
      [-4.45, 5.6, -13.2],
      [168, 224, 255],
      "Neon",
      {},
      [
        {
          className: "PointLight",
          name: "AeroDeskGlow",
          properties: {
            Brightness: { Float32: 1.15 },
            Range: { Float32: 14 },
            Color: { Color3: [0.55, 0.82, 1.0] },
          },
        },
      ]
    ),

    // Детализированный системный блок ATX с DVD-RW приводом и неоновым кулером
    makePart("PCTower", [1.95, 3.85, 3.6], [4.1, 5.6, -12.3], [26, 30, 38], "Metal"),
    makePart("PCTowerFrontBezel", [1.85, 3.75, 0.14], [4.1, 5.6, -10.45], [36, 42, 52], "SmoothPlastic"),
    makePart("PCDvdDriveBay", [1.45, 0.32, 0.16], [4.1, 6.95, -10.42], [20, 22, 28], "SmoothPlastic"),
    makePart("PCPowerLED", [0.32, 0.12, 0.16], [4.1, 6.35, -10.41], [54, 198, 255], "Neon"),
    makePart("PCHddLED", [0.14, 0.1, 0.16], [4.55, 6.35, -10.41], [92, 242, 128], "Neon"),
    makePart("PCIntakeFanGlow", [1.15, 1.15, 0.15], [4.1, 4.75, -10.42], [38, 158, 246], "Neon"),

    // Клавиатура с блоком клавиш, большой коврик и оптическая мышь с колесом
    makePart("KeyboardBody", [3.6, 0.15, 1.28], [-0.7, 3.76, -10.9], [32, 36, 44], "SmoothPlastic"),
    makePart("KeyboardKeycaps", [3.35, 0.08, 0.98], [-0.7, 3.86, -10.9], [52, 58, 68], "SmoothPlastic"),
    makePart("MousePad", [1.9, 0.05, 1.6], [1.95, 3.71, -10.9], [20, 88, 164], "Fabric"),
    makePart("MouseBody", [0.52, 0.22, 0.86], [1.95, 3.84, -10.9], [42, 46, 56], "SmoothPlastic"),
    makePart("MouseWheelGlow", [0.08, 0.08, 0.2], [1.95, 3.96, -11.12], [58, 198, 255], "Neon"),

    // Стереоколонки 2.0 с серебристыми диффузорами и зелёным индикатором питания
    makePart("SpeakerLeft", [0.85, 1.65, 0.85], [-3.75, 4.5, -12.8], [24, 26, 32], "SmoothPlastic"),
    makePart("SpeakerLeftCone", [0.5, 0.5, 0.1], [-3.75, 4.6, -12.34], [164, 174, 188], "Metal"),
    makePart("SpeakerRight", [0.85, 1.65, 0.85], [2.25, 4.5, -12.8], [24, 26, 32], "SmoothPlastic"),
    makePart("SpeakerRightCone", [0.5, 0.5, 0.1], [2.25, 4.6, -12.34], [164, 174, 188], "Metal"),
    makePart("SpeakerPowerLED", [0.1, 0.1, 0.1], [2.45, 3.95, -12.34], [68, 238, 112], "Neon"),

    // Глянцевый широкоформатный 24" монитор Samsung SyncMaster в стиле 2010 года
    makePart("MonitorStandBase", [2.1, 0.14, 1.5], [-0.75, 3.76, -13.0], [24, 28, 34], "Metal"),
    makePart("MonitorStandNeck", [0.42, 1.25, 0.34], [-0.75, 4.38, -13.08], [34, 40, 48], "Metal"),
    makePart("MonitorBezel", [5.6, 3.55, 0.26], [-0.75, 6.12, -13.0], [18, 20, 26], "SmoothPlastic"),
    makePart("MonitorPowerLED", [0.22, 0.07, 0.08], [1.75, 4.44, -12.84], [52, 188, 255], "Neon"),

    // Экран монитора с SurfaceGui и ProximityPrompt (смотрит гранью Back +Z прямо на кресло игрока)
    makePart(
      "Win7MonitorScreen",
      [5.22, 3.16, 0.08],
      [-0.75, 6.14, -12.84],
      [20, 118, 212],
      "SmoothPlastic",
      {},
      [
        {
          className: "ProximityPrompt",
          name: "UseWindows7PCPrompt",
          properties: {
            ActionText: { String: "Открыть Windows 7" },
            ObjectText: { String: "Компьютер Windows 7 Максимальная (SP1)" },
            MaxActivationDistance: { Float32: 15 },
            HoldDuration: { Float32: 0 },
          },
        },
        {
          className: "SurfaceGui",
          name: "MonitorSurfaceGui",
          properties: {
            Face: { Enum: NormalIds.Back },
            SizingMode: { Enum: SizingModes.PixelsPerStud },
            PixelsPerStud: { Float32: 54 },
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
                    Size: { UDim2: [[1, -20], [1, -20]] },
                    Position: { UDim2: [[0, 10], [0, 10]] },
                    BackgroundTransparency: { Float32: 1 },
                    Text: { String: "Windows 7 Максимальная (SP1)\nНажмите [E], чтобы сесть за компьютер" },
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

  // Основное компьютерное кресло мастера и второе кресло напарника для кооператива (#93)
  const chairCf = rbxDom.types.cframeFromPosition(rbxDom.types.vector3(-0.75, 1.9, -7.8));
  roomChildren.push({
    className: "Seat",
    name: "PCChairSeat",
    properties: {
      Anchored: { Bool: true },
      Size: { Vector3: [2.5, 0.45, 2.5] },
      CFrame: { CFrame: chairCf },
      Color: { Color3uint8: [32, 36, 44] },
      Material: { Enum: Materials.Fabric },
    },
  });
  roomChildren.push(makePart("ChairBackrest", [2.5, 2.9, 0.38], [-0.75, 3.45, -6.68], [32, 36, 44], "Fabric"));
  roomChildren.push(makePart("ChairArmLeft", [0.28, 0.9, 2.0], [-1.95, 2.55, -7.8], [48, 52, 62], "Metal"));
  roomChildren.push(makePart("ChairArmRight", [0.28, 0.9, 2.0], [0.45, 2.55, -7.8], [48, 52, 62], "Metal"));
  roomChildren.push(makePart("ChairBase", [0.5, 1.7, 0.5], [-0.75, 0.85, -7.8], [64, 70, 80], "Metal"));

  const coopSeatCf = rbxDom.types.cframeFromPosition(rbxDom.types.vector3(2.8, 1.85, -7.6));
  roomChildren.push({
    className: "Seat",
    name: "CoopPartnerSeat",
    properties: {
      Anchored: { Bool: true },
      Size: { Vector3: [2.1, 0.42, 2.1] },
      CFrame: { CFrame: coopSeatCf },
      Color: { Color3uint8: [44, 62, 92] },
      Material: { Enum: Materials.Fabric },
    },
  });
  roomChildren.push(makePart("CoopChairLeg", [0.45, 1.65, 0.45], [2.8, 0.82, -7.6], [64, 70, 80], "Metal"));

  const spawnCf = rbxDom.types.cframeFromPosition(rbxDom.types.vector3(0, 0.55, -1.5));
  roomChildren.push({
    className: "SpawnLocation",
    name: "SpawnLocation",
    properties: {
      Anchored: { Bool: true },
      Size: { Vector3: [6, 0.2, 6] },
      CFrame: { CFrame: spawnCf },
      Color: { Color3uint8: [58, 124, 196] },
      Transparency: { Float32: 0.7 },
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
          Brightness: { Float32: 2.15 },
          ClockTime: { Float32: 18.2 },
          Ambient: { Color3: [0.38, 0.42, 0.5] },
          OutdoorAmbient: { Color3: [0.44, 0.5, 0.62] },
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
