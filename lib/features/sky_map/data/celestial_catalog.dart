import 'package:flutter/material.dart';

enum CelestialType { star, planet, messier }

class CelestialObject {
  final String id;
  final String name;
  final String commonName;
  final double ra; // Right Ascension in hours (0h to 24h)
  final double dec; // Declination in degrees (-90° to +90°)
  final double magnitude; // Apparent brightness (lower is brighter)
  final String distance; // Light years or AU
  final CelestialType type;
  final Color color;
  final String description;
  final String scientificDetails; // For advanced mode

  CelestialObject({
    required this.id,
    required this.name,
    required this.commonName,
    required this.ra,
    required this.dec,
    required this.magnitude,
    required this.distance,
    required this.type,
    required this.color,
    required this.description,
    required this.scientificDetails,
  });
}

class ConstellationLine {
  final String starId1;
  final String starId2;

  ConstellationLine(this.starId1, this.starId2);
}

class CelestialCatalog {
  static final List<CelestialObject> objects = [
    // Bright Stars
    CelestialObject(
      id: 'star_polaris',
      name: 'Alpha Ursae Minoris',
      commonName: 'Polaris (North Star)',
      ra: 2.53,
      dec: 89.26,
      magnitude: 1.97,
      distance: '447 light years',
      type: CelestialType.star,
      color: Colors.white,
      description:
          'The anchor star of the Northern Sky. Located almost directly above Earth\'s rotational North Pole.',
      scientificDetails:
          'Spectral Type: F7Ib-II. Massive yellow supergiant. RA: 02h 31m 49s, Dec: +89° 15\' 51\".',
    ),
    CelestialObject(
      id: 'star_sirius',
      name: 'Alpha Canis Majoris',
      commonName: 'Sirius (Dog Star)',
      ra: 6.75,
      dec: -16.72,
      magnitude: -1.46,
      distance: '8.6 light years',
      type: CelestialType.star,
      color: Colors.lightBlue.shade100,
      description:
          'The brightest star in the night sky. A binary star system containing a main-sequence star and a white dwarf.',
      scientificDetails:
          'Spectral Type: A1V. Luminosity: 25x Sun. RA: 06h 45m 08s, Dec: -16° 42\' 58\".',
    ),
    CelestialObject(
      id: 'star_betelgeuse',
      name: 'Alpha Orionis',
      commonName: 'Betelgeuse',
      ra: 5.92,
      dec: 7.41,
      magnitude: 0.50,
      distance: '642 light years',
      type: CelestialType.star,
      color: Colors.orangeAccent,
      description:
          'A massive red supergiant star marking the shoulder of Orion. Nearing the end of its life, expected to explode as a supernova.',
      scientificDetails:
          'Spectral Type: M1-M2Ia-ab. Radius: 900x Sun. RA: 05h 55m 10s, Dec: +07° 24\' 25\".',
    ),
    CelestialObject(
      id: 'star_rigel',
      name: 'Beta Orionis',
      commonName: 'Rigel',
      ra: 5.25,
      dec: -8.20,
      magnitude: 0.13,
      distance: '860 light years',
      type: CelestialType.star,
      color: Colors.cyan.shade100,
      description:
          'The brightest star in Orion. A blue supergiant that shines with the luminosity of 120,000 suns.',
      scientificDetails:
          'Spectral Type: B8Ia. Binary-triple star system. RA: 05h 14m 32s, Dec: -08° 12\' 06\".',
    ),
    CelestialObject(
      id: 'star_vega',
      name: 'Alpha Lyrae',
      commonName: 'Vega',
      ra: 18.62,
      dec: 38.78,
      magnitude: 0.03,
      distance: '25 light years',
      type: CelestialType.star,
      color: Colors.white,
      description:
          'A beautiful blue-white star. Used historically as the zero-baseline reference point for star magnitudes.',
      scientificDetails:
          'Spectral Type: A0V. Rotates rapidly at 274 km/s. RA: 18h 36m 56s, Dec: +38° 47\' 01\".',
    ),
    CelestialObject(
      id: 'star_capella',
      name: 'Alpha Aurigae',
      commonName: 'Capella',
      ra: 5.28,
      dec: 46.00,
      magnitude: 0.08,
      distance: '42.9 light years',
      type: CelestialType.star,
      color: Colors.yellow.shade100,
      description:
          'The golden star of Auriga. It is actually a quadruple star system consisting of two bright binary pairs.',
      scientificDetails:
          'Spectral Type: G8III / G1III. RA: 05h 16m 41s, Dec: +45° 59\' 53\".',
    ),
    CelestialObject(
      id: 'star_arcturus',
      name: 'Alpha Boötis',
      commonName: 'Arcturus',
      ra: 14.26,
      dec: 19.18,
      magnitude: -0.05,
      distance: '36.7 light years',
      type: CelestialType.star,
      color: Colors.orange.shade100,
      description:
          'A red giant star in Boötes. The brightest star in the northern celestial hemisphere.',
      scientificDetails:
          'Spectral Type: K1.5IIIp. High proper motion. RA: 14h 15m 39s, Dec: +19° 10\' 56\".',
    ),

    // Planets
    CelestialObject(
      id: 'planet_venus',
      name: 'Venus',
      commonName: 'Venus (Evening Star)',
      ra: 4.5,
      dec: 15.0,
      magnitude: -3.9,
      distance: '0.72 AU',
      type: CelestialType.planet,
      color: Colors.amber,
      description:
          'The second planet from the sun, covered in dense heat-trapping carbon-dioxide clouds. Shines extremely bright.',
      scientificDetails:
          'Atmospheric pressure: 92 bars. Orbital Period: 224.7 days. Diameter: 12,104 km.',
    ),
    CelestialObject(
      id: 'planet_mars',
      name: 'Mars',
      commonName: 'Mars (Red Planet)',
      ra: 8.2,
      dec: 22.0,
      magnitude: 1.20,
      distance: '1.52 AU',
      type: CelestialType.planet,
      color: Colors.redAccent,
      description:
          'A cold, iron-rich desert world with thin CO2 atmosphere. Shows distinct red coloring visible to the naked eye.',
      scientificDetails:
          'Gravity: 0.38g. Two moons: Phobos & Deimos. RA: 08h 12m, Dec: +22° 00\'.',
    ),
    CelestialObject(
      id: 'planet_jupiter',
      name: 'Jupiter',
      commonName: 'Jupiter',
      ra: 12.4,
      dec: -2.0,
      magnitude: -2.1,
      distance: '5.20 AU',
      type: CelestialType.planet,
      color: Colors.orange.shade300,
      description:
          'The largest gas giant in our solar system, famous for its Great Red Spot and collection of moons.',
      scientificDetails:
          'Mass: 318x Earth. 95 known moons. RA: 12h 24m, Dec: -02° 00\'.',
    ),

    // Deep Sky Messier Objects
    CelestialObject(
      id: 'messier_andromeda',
      name: 'Messier 31',
      commonName: 'Andromeda Galaxy',
      ra: 0.71,
      dec: 41.27,
      magnitude: 3.44,
      distance: '2.5 million light years',
      type: CelestialType.messier,
      color: Colors.purple.shade200,
      description:
          'A massive spiral galaxy in our Local Group, on a collision course with our Milky Way in 4.5 billion years.',
      scientificDetails:
          'Type: SA(s)b. Contains ~1 trillion stars. RA: 00h 42m 44s, Dec: +41° 16\' 09\".',
    ),
    CelestialObject(
      id: 'messier_orion_nebula',
      name: 'Messier 42',
      commonName: 'Orion Nebula',
      ra: 5.59,
      dec: -5.38,
      magnitude: 4.0,
      distance: '1,344 light years',
      type: CelestialType.messier,
      color: Colors.pink.shade200,
      description:
          'A stellar nursery where new stars are actively forming. The closest region of massive star formation to Earth.',
      scientificDetails:
          'Size: 24 light-years across. RA: 05h 35m 17s, Dec: -05° 23\' 28\".',
    ),
    CelestialObject(
      id: 'messier_pleiades',
      name: 'Messier 45',
      commonName: 'Pleiades (Seven Sisters)',
      ra: 3.78,
      dec: 24.12,
      magnitude: 1.60,
      distance: '444 light years',
      type: CelestialType.messier,
      color: Colors.blue.shade100,
      description:
          'A spectacular open cluster of hot B-type stars located in the constellation of Taurus.',
      scientificDetails:
          'Age: 100 million years. RA: 03h 47m 24s, Dec: +24° 07\' 00\".',
    ),
  ];

  static final List<ConstellationLine> constellationLines = [
    // Orion lines
    ConstellationLine('star_betelgeuse', 'star_rigel'),
    ConstellationLine(
      'star_betelgeuse',
      'star_capella',
    ), // Projected constellation link
    ConstellationLine('star_rigel', 'star_capella'),
    ConstellationLine('star_sirius', 'star_betelgeuse'),
  ];
}
