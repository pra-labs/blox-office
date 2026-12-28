--!strict
-- OfficeMaterials.luau
-- Reusable PBR material definitions for blox-office base-map & new episodes.
-- Values derived from https://physicallybased.info/ (CC0-1.0) via shared/materials/pbr-materials.json.
-- Texture map fields are left empty until Material Maker (https://www.materialmaker.org/materials?type=material)
-- tileable PBR maps are baked, uploaded to Roblox, and filled in with rbxassetid:// URIs.

export type MaterialSpec = {
	name: string,
	baseMaterial: Enum.Material,
	physicallyBasedRef: string,
	color: Color3,
	metalness: number,
	roughness: number,
	transparency: number?,
	reflectance: number?,
	studsPerTile: number,
	materialMakerQuery: string,
	textures: {
		ColorMap: string,
		NormalMap: string,
		RoughnessMap: string,
		MetalnessMap: string,
	},
}

local OfficeMaterials = {}

OfficeMaterials.Specs = {
	MonitorFrame = {
		name = "OfficeMonitorFrame",
		baseMaterial = Enum.Material.Metal,
		physicallyBasedRef = "Aluminum (Anodized Black)",
		color = Color3.fromRGB(36, 38, 42),
		metalness = 1.0,
		roughness = 0.30,
		studsPerTile = 4,
		materialMakerQuery = "anodized metal",
		textures = { ColorMap = "", NormalMap = "", RoughnessMap = "", MetalnessMap = "" },
	},
	ChairBase = {
		name = "OfficeChairBase",
		baseMaterial = Enum.Material.Metal,
		physicallyBasedRef = "Cast Iron",
		color = Color3.fromRGB(64, 66, 70),
		metalness = 1.0,
		roughness = 0.30,
		studsPerTile = 4,
		materialMakerQuery = "painted metal",
		textures = { ColorMap = "", NormalMap = "", RoughnessMap = "", MetalnessMap = "" },
	},
	FloorConcrete = {
		name = "OfficeFloorConcrete",
		baseMaterial = Enum.Material.Concrete,
		physicallyBasedRef = "Concrete",
		color = Color3.fromRGB(140, 140, 138),
		metalness = 0.0,
		roughness = 0.50,
		studsPerTile = 8,
		materialMakerQuery = "concrete",
		textures = { ColorMap = "", NormalMap = "", RoughnessMap = "", MetalnessMap = "" },
	},
	DeskSurface = {
		name = "OfficeDeskWood",
		baseMaterial = Enum.Material.Wood,
		physicallyBasedRef = "Wood (Matte Laminate)",
		color = Color3.fromRGB(178, 146, 112),
		metalness = 0.0,
		roughness = 0.55,
		studsPerTile = 6,
		materialMakerQuery = "wood",
		textures = { ColorMap = "", NormalMap = "", RoughnessMap = "", MetalnessMap = "" },
	},
	CubicleFabric = {
		name = "OfficeCubicleFabric",
		baseMaterial = Enum.Material.Fabric,
		physicallyBasedRef = "Fabric (Matte)",
		color = Color3.fromRGB(78, 94, 112),
		metalness = 0.0,
		roughness = 0.90,
		studsPerTile = 4,
		materialMakerQuery = "fabric",
		textures = { ColorMap = "", NormalMap = "", RoughnessMap = "", MetalnessMap = "" },
	},
	GlassPartition = {
		name = "OfficeGlassPartition",
		baseMaterial = Enum.Material.Glass,
		physicallyBasedRef = "Glass (Soda-lime)",
		color = Color3.fromRGB(220, 236, 240),
		metalness = 0.0,
		roughness = 0.05,
		transparency = 0.72,
		reflectance = 0.12,
		studsPerTile = 8,
		materialMakerQuery = "glass",
		textures = { ColorMap = "", NormalMap = "", RoughnessMap = "", MetalnessMap = "" },
	},
	Chalkboard = {
		name = "OfficeChalkboard",
		baseMaterial = Enum.Material.Slate,
		physicallyBasedRef = "Blackboard",
		color = Color3.fromRGB(34, 40, 38),
		metalness = 0.0,
		roughness = 0.90,
		studsPerTile = 6,
		materialMakerQuery = "chalkboard",
		textures = { ColorMap = "", NormalMap = "", RoughnessMap = "", MetalnessMap = "" },
	},
	ShippingBox = {
		name = "OfficeCardboard",
		baseMaterial = Enum.Material.Cardboard,
		physicallyBasedRef = "Cardboard",
		color = Color3.fromRGB(168, 134, 96),
		metalness = 0.0,
		roughness = 0.50,
		studsPerTile = 4,
		materialMakerQuery = "cardboard",
		textures = { ColorMap = "", NormalMap = "", RoughnessMap = "", MetalnessMap = "" },
	},
} :: { [string]: MaterialSpec }

--- Apply a MaterialSpec to a BasePart (uses scalar properties immediately,
--- and attaches/updates a SurfaceAppearance if texture URIs are populated).
function OfficeMaterials.applyToPart(part: BasePart, specKey: string): boolean
	local spec = OfficeMaterials.Specs[specKey]
	if not spec then
		warn("[OfficeMaterials] Unknown specKey:", specKey)
		return false
	end

	part.Material = spec.baseMaterial
	part.Color = spec.color
	if spec.transparency ~= nil then
		part.Transparency = spec.transparency
	end
	if spec.reflectance ~= nil then
		part.Reflectance = spec.reflectance
	end

	local hasTexture = spec.textures.ColorMap ~= ""
		or spec.textures.NormalMap ~= ""
		or spec.textures.RoughnessMap ~= ""
		or spec.textures.MetalnessMap ~= ""

	if hasTexture and part:IsA("MeshPart") then
		local sa = part:FindFirstChildOfClass("SurfaceAppearance") or Instance.new("SurfaceAppearance")
		sa.ColorMap = spec.textures.ColorMap
		sa.NormalMap = spec.textures.NormalMap
		sa.RoughnessMap = spec.textures.RoughnessMap
		sa.MetalnessMap = spec.textures.MetalnessMap
		sa.Parent = part
	end

	return true
end

return OfficeMaterials
