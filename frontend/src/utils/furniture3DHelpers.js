import * as THREE from 'three';
import {
  applyAnisotropicFiltering,
  getMicroImperfectionTexture,
  getDetailedFabricTextures,
  getDetailedLeatherTextures,
  getDetailedWoodTextures,
  getBrushedMetalTextures,
  getMarbleTexture,
} from './roomTextures';

/**
 * Bản đồ model 3D chất lượng cao (CC0 PolyHaven & Khronos GLTF/GLB) theo vai trò trong phòng.
 */
export const ROLE_TO_MODEL_MAP = {
  SOFA: '/models/furniture/sofa_luxury.glb',
  ARMCHAIR: '/models/furniture/armchair_barcelona.glb',
  LOUNGE_CHAIR: '/models/furniture/lounge_chair/scene.gltf',
  COFFEE_TABLE: '/models/furniture/modern_coffee_table/scene.gltf',
  TV_STAND: '/models/furniture/cabinet/scene.gltf',
  DINING_TABLE: '/models/furniture/dining_table_wood/scene.gltf',
  DINING_CHAIR: '/models/furniture/dining_chair/scene.gltf',
  BAR_STOOL: '/models/furniture/bar_stool/scene.gltf',
  BED: '/models/furniture/double_bed/scene.gltf',
  WARDROBE: '/models/furniture/cabinet/scene.gltf',
  DRAWER: '/models/furniture/drawer_cabinet/scene.gltf',
  DESK: '/models/furniture/office_desk/scene.gltf',
  OFFICE_CHAIR: '/models/furniture/office_chair/scene.gltf',
  BOOKSHELF: '/models/furniture/wood_shelf/scene.gltf',
  FLOOR_LAMP: '/models/furniture/lamp/scene.gltf',
  MIRROR: '/models/furniture/mirror_decor/scene.gltf',
  OUTDOOR_SET: '/models/furniture/outdoor_set/scene.gltf',
  PLANT: '/models/furniture/plant/scene.gltf',
};

/**
 * Trả về đường dẫn GLB/GLTF hoặc 'procedural:...' cho các dòng đặc thù (bếp từ, hút mùi, tủ bếp, xích đu).
 */
export function resolveProductModelSource(product) {
  const name = (product?.name || '').toLowerCase();
  const slug = (product?.slug || '').toLowerCase();
  const cat = (product?.category?.slug || product?.category?.name || '').toLowerCase();
  const role = product?.roomPlacementRole;

  // 1. Các thiết bị & tủ bếp chuyên biệt dùng Procedural 3D chi tiết cao
  if (name.includes('bếp từ') || slug.includes('induction') || slug.includes('bosch')) {
    return 'procedural:cooktop';
  }
  if (name.includes('hút mùi') || slug.includes('hut-mui')) {
    return 'procedural:hood';
  }
  if (name.includes('tủ bếp') || cat.includes('tu-bep')) {
    return 'procedural:kitchen-cabinet';
  }
  if (name.includes('xích đu') || name.includes('đu đỉa') || slug.includes('swing')) {
    return 'procedural:swing-chair';
  }
  if (name.includes('thảm') || role === 'RUG') {
    return 'procedural:rug';
  }

  // 2. Ưu tiên model_3d_url cụ thể nếu trỏ tới thư mục /models/furniture/ (trừ model cũ cấp thấp khi có bản mới tốt hơn)
  if (
    product?.model3dUrl &&
    (product.model3dUrl.endsWith('.glb') || product.model3dUrl.endsWith('.gltf')) &&
    product.model3dUrl.startsWith('/models/furniture/')
  ) {
    return product.model3dUrl;
  }

  // 3. Phân loại thông minh theo tên sản phẩm & danh mục để chọn đúng model chi tiết
  if (name.includes('gương') || slug.includes('guong')) {
    return ROLE_TO_MODEL_MAP.MIRROR;
  }
  if (name.includes('ghế bar') || slug.includes('bar')) {
    return ROLE_TO_MODEL_MAP.BAR_STOOL;
  }
  if (name.includes('đầu giường') || name.includes('tab ') || slug.includes('drawer')) {
    return ROLE_TO_MODEL_MAP.DRAWER;
  }
  if (name.includes('sân vườn') || name.includes('ban công') || cat.includes('ngoai-troi')) {
    if (name.includes('ghế bành') || name.includes('thư giãn')) {
      return ROLE_TO_MODEL_MAP.LOUNGE_CHAIR;
    }
    return ROLE_TO_MODEL_MAP.OUTDOOR_SET;
  }
  if (role === 'SOFA' || name.includes('sofa')) {
    if (name.includes('armchair') || name.includes('barcelona') || name.includes('đơn')) {
      return ROLE_TO_MODEL_MAP.ARMCHAIR;
    }
    if (
      name.includes('scandi') ||
      name.includes('bắc âu') ||
      name.includes('linen') ||
      name.includes('kivik') ||
      name.includes('friheten') ||
      name.includes('oslo') ||
      name.includes('2 chỗ')
    ) {
      return '/models/furniture/sofa_scandi/scene.gltf';
    }
    return ROLE_TO_MODEL_MAP.SOFA;
  }
  if (name.includes('armchair') || name.includes('barcelona')) {
    return ROLE_TO_MODEL_MAP.ARMCHAIR;
  }
  if (name.includes('đọc sách') || name.includes('thư giãn') || name.includes('poäng') || name.includes('bành')) {
    return ROLE_TO_MODEL_MAP.LOUNGE_CHAIR;
  }
  if (name.includes('ghế ăn') || slug.includes('ghe-an')) {
    return ROLE_TO_MODEL_MAP.DINING_CHAIR;
  }
  if (role === 'OFFICE_CHAIR' || name.includes('công thái học') || name.includes('sihoo') || name.includes('aeron') || name.includes('ghế làm việc')) {
    return ROLE_TO_MODEL_MAP.OFFICE_CHAIR;
  }
  if (role === 'COFFEE_TABLE' || name.includes('bàn trà') || name.includes('bàn sofa') || name.includes('venus') || name.includes('aurora')) {
    return ROLE_TO_MODEL_MAP.COFFEE_TABLE;
  }
  if (role === 'DINING_TABLE' || name.includes('bàn ăn') || name.includes('royal') || name.includes('skogsta') || name.includes('ekedalen')) {
    return ROLE_TO_MODEL_MAP.DINING_TABLE;
  }
  if (role === 'BED' || name.includes('giường') || name.includes('cũi') || cat.includes('giuong')) {
    if (name.includes('trẻ em') || name.includes('em bé') || name.includes('tatami') || name.includes('cũi')) {
      return '/models/furniture/bed/scene.gltf';
    }
    return ROLE_TO_MODEL_MAP.BED;
  }
  if (role === 'DESK' || name.includes('bàn làm việc') || name.includes('bàn học') || name.includes('smartdesk') || name.includes('flexispot') || name.includes('nâng hạ')) {
    return ROLE_TO_MODEL_MAP.DESK;
  }
  if (role === 'BOOKSHELF' || name.includes('kệ sách') || name.includes('kệ vuông') || name.includes('lưu trữ') || name.includes('kệ treo')) {
    if (name.includes('loft') || name.includes('thép') || name.includes('treo tường')) {
      return '/models/furniture/bookshelf/scene.gltf';
    }
    return ROLE_TO_MODEL_MAP.BOOKSHELF;
  }
  if (role === 'TV_STAND' || role === 'WARDROBE' || name.includes('kệ tivi') || name.includes('tủ quần áo') || name.includes('tủ')) {
    return ROLE_TO_MODEL_MAP.WARDROBE;
  }
  if (role === 'FLOOR_LAMP' || name.includes('đèn')) {
    return ROLE_TO_MODEL_MAP.FLOOR_LAMP;
  }
  if (role === 'PLANT' || name.includes('cây') || name.includes('bình gốm')) {
    return ROLE_TO_MODEL_MAP.PLANT;
  }

  if (cat.includes('ban') || name.includes('bàn')) return ROLE_TO_MODEL_MAP.DINING_TABLE;
  if (cat.includes('ghe') || name.includes('ghế')) return ROLE_TO_MODEL_MAP.DINING_CHAIR;
  return ROLE_TO_MODEL_MAP.SOFA;
}

/**
 * Xác định loại bộ phận của mesh để giữ chân kim loại / kính / phụ kiện khi đổi màu chất liệu chính.
 */
export function classifyMeshRole(mesh, item) {
  const role = item?.roomPlacementRole || '';
  const name = ((mesh.name || '') + ' ' + (mesh.material?.name || '')).toLowerCase();

  const isHardwareOrMetal =
    name.includes('metal') ||
    name.includes('chrome') ||
    name.includes('brass') ||
    name.includes('gold') ||
    name.includes('steel') ||
    name.includes('iron') ||
    name.includes('leg') ||
    name.includes('frame') ||
    name.includes('handle') ||
    name.includes('screw') ||
    name.includes('bolt') ||
    name.includes('base');

  const isGlass =
    name.includes('glass') ||
    name.includes('mirror') ||
    name.includes('window') ||
    name.includes('screen');

  const isFoliageOrPot =
    name.includes('leaf') ||
    name.includes('leaves') ||
    name.includes('plant') ||
    name.includes('pot') ||
    role === 'PLANT';

  const isFabric =
    name.includes('fabric') ||
    name.includes('cushion') ||
    name.includes('cloth') ||
    name.includes('pillow') ||
    name.includes('blanket') ||
    name.includes('mattress') ||
    name.includes('sofa') ||
    (role === 'BED' && !name.includes('wood') && !isHardwareOrMetal);

  const isLeather =
    name.includes('leather') ||
    name.includes('da') ||
    (role === 'SOFA' && !isHardwareOrMetal && !isFabric) ||
    (role === 'ARMCHAIR' && !isHardwareOrMetal);

  const isWood =
    name.includes('wood') ||
    name.includes('timber') ||
    name.includes('oak') ||
    name.includes('walnut') ||
    name.includes('table') ||
    name.includes('shelf') ||
    name.includes('cabinet') ||
    role === 'DINING_TABLE' ||
    role === 'TV_STAND' ||
    role === 'BOOKSHELF' ||
    role === 'DESK';

  return {
    isHardwareOrMetal,
    isGlass,
    isFoliageOrPot,
    isFabric,
    isLeather,
    isWood,
    // Bề mặt chính cho phép khách đổi màu/chất liệu trong customizer
    isPrimaryCustomSurface: !isHardwareOrMetal && !isGlass && !isFoliageOrPot,
  };
}

/**
 * Nâng cấp toàn bộ vật liệu của mô hình GLTF/GLB lên MeshPhysicalMaterial chuẩn studio PBR
 * và lưu lại trạng thái gốc vào mesh.userData.originalPbr để có thể khôi phục chế độ "Nguyên bản".
 */
export function upgradePbrMaterials(model, renderer, item) {
  const detailedFabric = getDetailedFabricTextures();
  const detailedLeather = getDetailedLeatherTextures();
  const detailedWood = getDetailedWoodTextures();
  const brushedMetal = getBrushedMetalTextures();
  const microImperfection = getMicroImperfectionTexture();

  model.traverse((child) => {
    if (!child.isMesh || !child.material) return;
    const rawMats = Array.isArray(child.material) ? child.material : [child.material];
    const clonedMat = rawMats[0].clone();

    [clonedMat.map, clonedMat.normalMap, clonedMat.roughnessMap, clonedMat.metalnessMap, clonedMat.aoMap].forEach(
      (tex) => {
        if (tex && renderer) applyAnisotropicFiltering(tex, renderer);
      }
    );

    const flags = classifyMeshRole(child, item);
    let finalMat = clonedMat;

    if (flags.isGlass) {
      finalMat = new THREE.MeshPhysicalMaterial({
        name: clonedMat.name,
        color: 0xffffff,
        transmission: 0.94,
        opacity: 1.0,
        transparent: true,
        roughness: 0.04,
        ior: 1.52,
        thickness: 0.05,
        specularIntensity: 1.0,
        envMapIntensity: 1.25,
      });
    } else if (flags.isFabric) {
      finalMat = new THREE.MeshPhysicalMaterial({
        name: clonedMat.name,
        map: clonedMat.map,
        color: clonedMat.color ? clonedMat.color.clone() : new THREE.Color(0xffffff),
        roughness: Math.max(clonedMat.roughness ?? 0.85, 0.82),
        metalness: 0.02,
        normalMap: clonedMat.normalMap || detailedFabric.normalMap,
        normalScale: new THREE.Vector2(0.85, 0.85),
        roughnessMap: clonedMat.roughnessMap || detailedFabric.roughnessMap,
        aoMap: clonedMat.aoMap || null,
        sheen: 0.42,
        sheenRoughness: 0.58,
        sheenColor: new THREE.Color(0xe5e0d6),
        envMapIntensity: 0.9,
      });
    } else if (flags.isLeather) {
      finalMat = new THREE.MeshPhysicalMaterial({
        name: clonedMat.name,
        map: clonedMat.map,
        color: clonedMat.color ? clonedMat.color.clone() : new THREE.Color(0xffffff),
        roughness: 0.46,
        metalness: 0.04,
        normalMap: clonedMat.normalMap || detailedLeather.normalMap,
        normalScale: new THREE.Vector2(0.9, 0.9),
        roughnessMap: clonedMat.roughnessMap || detailedLeather.roughnessMap,
        aoMap: clonedMat.aoMap || null,
        clearcoat: 0.16,
        clearcoatRoughness: 0.36,
        specularIntensity: 0.85,
        envMapIntensity: 1.0,
      });
    } else if (flags.isHardwareOrMetal && !clonedMat.map) {
      finalMat = new THREE.MeshPhysicalMaterial({
        name: clonedMat.name,
        color: clonedMat.color ? clonedMat.color.clone() : new THREE.Color(0xc8c8cc),
        metalness: 0.92,
        roughness: 0.2,
        normalMap: clonedMat.normalMap || brushedMetal?.normalMap || null,
        normalScale: new THREE.Vector2(0.4, 0.4),
        clearcoat: 0.25,
        envMapIntensity: 1.15,
      });
    } else if (flags.isWood) {
      finalMat = new THREE.MeshPhysicalMaterial({
        name: clonedMat.name,
        map: clonedMat.map,
        color: clonedMat.color ? clonedMat.color.clone() : new THREE.Color(0xffffff),
        roughness: clonedMat.roughness ?? 0.44,
        metalness: clonedMat.metalness ?? 0.04,
        normalMap: clonedMat.normalMap || detailedWood.normalMap,
        normalScale: new THREE.Vector2(0.65, 0.65),
        roughnessMap: clonedMat.roughnessMap || detailedWood.roughnessMap,
        aoMap: clonedMat.aoMap || null,
        clearcoat: 0.3,
        clearcoatRoughness: 0.28,
        envMapIntensity: 0.95,
      });
    } else {
      finalMat = new THREE.MeshPhysicalMaterial({
        name: clonedMat.name,
        map: clonedMat.map,
        color: clonedMat.color ? clonedMat.color.clone() : new THREE.Color(0xffffff),
        roughness: clonedMat.roughness ?? 0.52,
        metalness: clonedMat.metalness ?? 0.06,
        normalMap: clonedMat.normalMap || null,
        roughnessMap: clonedMat.roughnessMap || microImperfection || null,
        metalnessMap: clonedMat.metalnessMap || null,
        aoMap: clonedMat.aoMap || null,
        envMapIntensity: 1.0,
      });
    }

    if (finalMat && !finalMat.roughnessMap && microImperfection) {
      finalMat.roughnessMap = microImperfection;
    }
    finalMat.needsUpdate = true;

    child.material = finalMat;
    child.userData.pbrFlags = flags;
    child.userData.originalPbr = {
      color: finalMat.color.clone(),
      map: finalMat.map,
      normalMap: finalMat.normalMap,
      roughnessMap: finalMat.roughnessMap,
      roughness: finalMat.roughness,
      metalness: finalMat.metalness,
      sheen: finalMat.sheen || 0,
      clearcoat: finalMat.clearcoat || 0,
    };
  });
}

/**
 * Áp dụng preset chất liệu trong Furniture3DViewer mà không phá hủy kết cấu chân/kim loại/kính,
 * và hỗ trợ hoàn nguyên về "original" (Nguyên Bản PBR).
 */
export function applyStudioMaterialPreset(meshes, preset, wireframeMode = false) {
  if (!meshes || meshes.length === 0) return;

  const detailedFabric = getDetailedFabricTextures();
  const detailedLeather = getDetailedLeatherTextures();
  const detailedWood = getDetailedWoodTextures();
  const marbleTex = getMarbleTexture();

  // Nếu mọi mesh đều được đánh dấu non-primary (hiếm gặp), fallback đổi màu tất cả trừ kính
  const hasPrimary = meshes.some((m) => m.userData?.pbrFlags?.isPrimaryCustomSurface);

  meshes.forEach((mesh) => {
    const mat = mesh.material;
    if (!mat) return;

    mat.wireframe = wireframeMode;
    const orig = mesh.userData?.originalPbr;
    const flags = mesh.userData?.pbrFlags || {};

    if (preset.id === 'original') {
      if (orig) {
        mat.color.copy(orig.color);
        mat.map = orig.map;
        mat.normalMap = orig.normalMap;
        mat.roughnessMap = orig.roughnessMap;
        mat.roughness = orig.roughness;
        mat.metalness = orig.metalness;
        if ('sheen' in mat) mat.sheen = orig.sheen;
        if ('clearcoat' in mat) mat.clearcoat = orig.clearcoat;
        mat.needsUpdate = true;
      }
      return;
    }

    if (flags.isGlass || flags.isFoliageOrPot) {
      mat.needsUpdate = true;
      return;
    }

    // Giữ nguyên chân kim loại / khung thép / tay nắm đồng trừ khi model chỉ có 1 nhóm mesh
    if (hasPrimary && !flags.isPrimaryCustomSurface) {
      mat.needsUpdate = true;
      return;
    }

    mat.color.setHex(preset.color);
    mat.roughness = preset.roughness;
    mat.metalness = preset.metalness;

    if (preset.category === 'da') {
      mat.map = null;
      mat.normalMap = detailedLeather.normalMap;
      mat.roughnessMap = detailedLeather.roughnessMap;
      if ('sheen' in mat) mat.sheen = 0;
      if ('clearcoat' in mat) {
        mat.clearcoat = 0.2;
        mat.clearcoatRoughness = 0.34;
      }
    } else if (preset.category === 'vai') {
      mat.map = null;
      mat.normalMap = detailedFabric.normalMap;
      mat.roughnessMap = detailedFabric.roughnessMap;
      if ('sheen' in mat) {
        mat.sheen = 0.55;
        mat.sheenRoughness = 0.6;
        mat.sheenColor = new THREE.Color(0xf0ece4);
      }
      if ('clearcoat' in mat) mat.clearcoat = 0;
    } else if (preset.category === 'go') {
      mat.map = detailedWood.map || orig?.map || null;
      mat.normalMap = detailedWood.normalMap;
      mat.roughnessMap = detailedWood.roughnessMap;
      if ('sheen' in mat) mat.sheen = 0;
      if ('clearcoat' in mat) {
        mat.clearcoat = 0.35;
        mat.clearcoatRoughness = 0.24;
      }
    } else if (preset.category === 'da-stone') {
      mat.map = marbleTex?.map || null;
      mat.normalMap = orig?.normalMap || null;
      mat.roughnessMap = null;
      if ('sheen' in mat) mat.sheen = 0;
      if ('clearcoat' in mat) {
        mat.clearcoat = 0.5;
        mat.clearcoatRoughness = 0.14;
      }
    }

    mat.needsUpdate = true;
  });
}

/**
 * Xây dựng mô hình Procedural 3D chi tiết cao cho các danh mục đặc thù (Bếp từ Bosch, Máy hút mùi, Tủ bếp, Thảm, Xích đu).
 */
export function buildDetailedSpecialModel(type, product) {
  const group = new THREE.Group();
  const detailedWood = getDetailedWoodTextures();
  const detailedFabric = getDetailedFabricTextures();
  const brushedMetal = getBrushedMetalTextures();
  const marbleTex = getMarbleTexture();

  const wM = (product?.widthCm || 120) / 100;
  const dM = (product?.depthCm || 60) / 100;
  const hM = (product?.heightCm || 75) / 100;

  if (type === 'procedural:cooktop') {
    const w = Math.max(0.7, Math.min(wM, 1.0));
    const d = Math.max(0.5, Math.min(dM, 0.7));
    const glassMat = new THREE.MeshPhysicalMaterial({
      color: 0x101216,
      roughness: 0.06,
      metalness: 0.15,
      clearcoat: 0.9,
      clearcoatRoughness: 0.06,
    });
    const trimMat = new THREE.MeshPhysicalMaterial({
      color: 0xd4d7dc,
      metalness: 0.95,
      roughness: 0.18,
      normalMap: brushedMetal?.normalMap || null,
    });
    const zoneMat = new THREE.MeshStandardMaterial({
      color: 0xe6482e,
      emissive: 0xd9381e,
      emissiveIntensity: 0.45,
      roughness: 0.2,
    });

    // Stone counter plinth for realistic presentation
    const plinth = new THREE.Mesh(
      new THREE.BoxGeometry(w + 0.3, 0.14, d + 0.24),
      new THREE.MeshPhysicalMaterial({
        color: 0xedeae4,
        map: marbleTex?.map || null,
        roughness: 0.22,
        clearcoat: 0.4,
      })
    );
    plinth.position.y = 0.07;
    plinth.receiveShadow = true;
    plinth.castShadow = true;
    group.add(plinth);

    // Schott Ceran glass body
    const top = new THREE.Mesh(new THREE.BoxGeometry(w, 0.032, d), glassMat);
    top.position.y = 0.156;
    top.castShadow = true;
    group.add(top);

    // Stainless ComfortProfil side rails
    [-w / 2 - 0.008, w / 2 + 0.008].forEach((x) => {
      const rail = new THREE.Mesh(new THREE.BoxGeometry(0.016, 0.036, d), trimMat);
      rail.position.set(x, 0.156, 0);
      group.add(rail);
    });

    // 3 Induction cooking zones (1 large Maxx + 2 dual)
    const zones = [
      { x: -w * 0.24, z: 0, r: Math.min(w, d) * 0.25 },
      { x: w * 0.22, z: -d * 0.18, r: Math.min(w, d) * 0.16 },
      { x: w * 0.22, z: d * 0.18, r: Math.min(w, d) * 0.19 },
    ];
    zones.forEach((z) => {
      const ring = new THREE.Mesh(new THREE.TorusGeometry(z.r, 0.005, 12, 40), zoneMat);
      ring.rotation.x = Math.PI / 2;
      ring.position.set(z.x, 0.174, z.z);
      group.add(ring);

      const innerCross = new THREE.Mesh(new THREE.RingGeometry(z.r * 0.3, z.r * 0.34, 24), trimMat);
      innerCross.rotation.x = -Math.PI / 2;
      innerCross.position.set(z.x, 0.173, z.z);
      group.add(innerCross);
    });

    // DirectSelect Touch Control strip
    const touchBar = new THREE.Mesh(
      new THREE.PlaneGeometry(w * 0.72, 0.05),
      new THREE.MeshStandardMaterial({ color: 0xff7043, emissive: 0xff5722, emissiveIntensity: 0.3 })
    );
    touchBar.rotation.x = -Math.PI / 2;
    touchBar.position.set(0, 0.174, d * 0.38);
    group.add(touchBar);

  } else if (type === 'procedural:hood') {
    const steelMat = new THREE.MeshPhysicalMaterial({
      color: 0xd0d4da,
      metalness: 0.92,
      roughness: 0.2,
      normalMap: brushedMetal?.normalMap || null,
    });
    const darkGlassMat = new THREE.MeshPhysicalMaterial({
      color: 0x16181e,
      roughness: 0.08,
      metalness: 0.2,
      clearcoat: 0.9,
    });
    const ledMat = new THREE.MeshStandardMaterial({
      color: 0xfff3d6,
      emissive: 0xffe4a3,
      emissiveIntensity: 0.9,
    });

    // Chimney shaft
    const shaft = new THREE.Mesh(new THREE.BoxGeometry(0.32, 0.75, 0.28), steelMat);
    shaft.position.set(0, 0.92, -0.08);
    shaft.castShadow = true;
    group.add(shaft);

    // Lower housing & inclined glass canopy
    const body = new THREE.Mesh(new THREE.BoxGeometry(0.9, 0.14, 0.42), steelMat);
    body.position.set(0, 0.48, 0.02);
    body.castShadow = true;
    group.add(body);

    const canopy = new THREE.Mesh(new THREE.BoxGeometry(0.9, 0.48, 0.024), darkGlassMat);
    canopy.position.set(0, 0.62, 0.16);
    canopy.rotation.x = -0.45;
    canopy.castShadow = true;
    group.add(canopy);

    // Warm LED worktop strip
    const led = new THREE.Mesh(new THREE.BoxGeometry(0.76, 0.015, 0.03), ledMat);
    led.position.set(0, 0.405, 0.14);
    group.add(led);

  } else if (type === 'procedural:kitchen-cabinet') {
    const w = Math.max(1.8, Math.min(wM, 2.8));
    const d = 0.62;
    const acrylicMat = new THREE.MeshPhysicalMaterial({
      color: 0xf4f1eb,
      roughness: 0.14,
      metalness: 0.04,
      clearcoat: 0.75,
      clearcoatRoughness: 0.1,
    });
    const oakMat = new THREE.MeshPhysicalMaterial({
      color: 0x9b7048,
      map: detailedWood.map,
      normalMap: detailedWood.normalMap,
      roughness: 0.45,
      clearcoat: 0.25,
    });
    const stoneMat = new THREE.MeshPhysicalMaterial({
      color: 0xf7f6f2,
      map: marbleTex?.map || null,
      roughness: 0.2,
      clearcoat: 0.45,
    });
    const steelMat = new THREE.MeshPhysicalMaterial({ color: 0xc9cdd4, metalness: 0.94, roughness: 0.16 });

    // Lower cabinet bank + plinth
    const toeKick = new THREE.Mesh(new THREE.BoxGeometry(w * 0.96, 0.1, d * 0.88), oakMat);
    toeKick.position.set(0, 0.05, -0.02);
    group.add(toeKick);

    const lowerBody = new THREE.Mesh(new THREE.BoxGeometry(w, 0.72, d), acrylicMat);
    lowerBody.position.set(0, 0.46, 0);
    lowerBody.castShadow = true;
    lowerBody.receiveShadow = true;
    group.add(lowerBody);

    // 4 cabinet doors with recessed grooves & brass/steel pulls
    const doors = 4;
    const doorW = (w - 0.06) / doors;
    for (let i = 0; i < doors; i++) {
      const dx = -w / 2 + 0.03 + (i + 0.5) * doorW;
      const door = new THREE.Mesh(new THREE.BoxGeometry(doorW - 0.012, 0.68, 0.022), acrylicMat);
      door.position.set(dx, 0.46, d / 2 + 0.01);
      door.castShadow = true;
      group.add(door);

      const handle = new THREE.Mesh(new THREE.BoxGeometry(0.014, 0.18, 0.018), steelMat);
      handle.position.set(dx + (i % 2 === 0 ? doorW * 0.35 : -doorW * 0.35), 0.62, d / 2 + 0.028);
      group.add(handle);
    }

    // Quartz countertop
    const counter = new THREE.Mesh(new THREE.BoxGeometry(w + 0.03, 0.04, d + 0.03), stoneMat);
    counter.position.set(0, 0.84, 0.01);
    counter.castShadow = true;
    counter.receiveShadow = true;
    group.add(counter);

    // Stainless sink & gooseneck faucet
    const sink = new THREE.Mesh(new THREE.BoxGeometry(0.56, 0.015, 0.4), steelMat);
    sink.position.set(-w * 0.22, 0.862, 0.02);
    group.add(sink);

    const faucetStem = new THREE.Mesh(new THREE.CylinderGeometry(0.014, 0.016, 0.24, 16), steelMat);
    faucetStem.position.set(-w * 0.22, 0.98, -0.15);
    group.add(faucetStem);

    const faucetArc = new THREE.Mesh(new THREE.TorusGeometry(0.075, 0.012, 12, 24, Math.PI), steelMat);
    faucetArc.position.set(-w * 0.22, 1.1, -0.075);
    faucetArc.rotation.y = Math.PI / 2;
    group.add(faucetArc);

    // Upper oak-accent wall cabinets
    const upper = new THREE.Mesh(new THREE.BoxGeometry(w, 0.68, 0.36), oakMat);
    upper.position.set(0, 1.78, -d / 2 + 0.18);
    upper.castShadow = true;
    group.add(upper);

    // Undercabinet warm LED strip
    const ledStrip = new THREE.Mesh(
      new THREE.BoxGeometry(w * 0.92, 0.012, 0.02),
      new THREE.MeshStandardMaterial({ color: 0xfff0cc, emissive: 0xffd584, emissiveIntensity: 0.75 })
    );
    ledStrip.position.set(0, 1.435, -d / 2 + 0.32);
    group.add(ledStrip);

  } else if (type === 'procedural:swing-chair') {
    const steelMat = new THREE.MeshPhysicalMaterial({ color: 0x202226, metalness: 0.85, roughness: 0.28 });
    const rattanMat = new THREE.MeshPhysicalMaterial({
      color: 0x9b7650,
      map: detailedWood.map,
      normalMap: detailedWood.normalMap,
      roughness: 0.62,
    });
    const cushionMat = new THREE.MeshPhysicalMaterial({
      color: 0xf4efe6,
      normalMap: detailedFabric.normalMap,
      roughness: 0.88,
      sheen: 0.45,
      sheenColor: new THREE.Color(0xffffff),
    });

    // Circular base + curved stand pole
    const baseRing = new THREE.Mesh(new THREE.TorusGeometry(0.48, 0.024, 16, 48), steelMat);
    baseRing.rotation.x = Math.PI / 2;
    baseRing.position.y = 0.024;
    baseRing.castShadow = true;
    group.add(baseRing);

    const standPole = new THREE.Mesh(new THREE.CylinderGeometry(0.024, 0.028, 1.85, 16), steelMat);
    standPole.position.set(0, 0.94, -0.35);
    standPole.rotation.x = 0.14;
    standPole.castShadow = true;
    group.add(standPole);

    const armTop = new THREE.Mesh(new THREE.TorusGeometry(0.28, 0.022, 14, 28, Math.PI * 0.65), steelMat);
    armTop.position.set(0, 1.72, -0.02);
    armTop.rotation.y = Math.PI / 2;
    group.add(armTop);

    // Egg basket shell
    const basket = new THREE.Mesh(
      new THREE.SphereGeometry(0.48, 28, 24, 0, Math.PI * 1.45, 0.15, Math.PI * 0.85),
      rattanMat
    );
    basket.rotation.y = Math.PI * 0.78;
    basket.position.set(0, 0.95, 0.06);
    basket.castShadow = true;
    group.add(basket);

    // Plush seat cushion
    const cushion = new THREE.Mesh(new THREE.SphereGeometry(0.32, 20, 16), cushionMat);
    cushion.scale.set(1.15, 0.45, 1.0);
    cushion.position.set(0, 0.72, 0.1);
    cushion.castShadow = true;
    group.add(cushion);

  } else {
    // High-detail woven Scandinavian rug with fringe border
    const rugW = Math.max(1.6, Math.min(wM || 2.4, 2.8));
    const rugD = Math.max(1.1, Math.min(dM || 1.6, 2.0));
    const rugMat = new THREE.MeshPhysicalMaterial({
      color: 0xdad5cc,
      normalMap: detailedFabric.normalMap,
      roughnessMap: detailedFabric.roughnessMap,
      roughness: 0.94,
      sheen: 0.55,
      sheenColor: new THREE.Color(0xffffff),
    });
    const borderMat = new THREE.MeshPhysicalMaterial({ color: 0x8f7a66, roughness: 0.9 });

    const body = new THREE.Mesh(new THREE.BoxGeometry(rugW, 0.022, rugD), rugMat);
    body.position.y = 0.011;
    body.receiveShadow = true;
    body.castShadow = true;
    group.add(body);

    const inlay = new THREE.Mesh(new THREE.BoxGeometry(rugW * 0.82, 0.025, rugD * 0.76), borderMat);
    inlay.position.y = 0.012;
    group.add(inlay);
  }

  return group;
}
