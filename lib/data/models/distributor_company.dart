class DistributorCompany {
  /// Power Division's shared complaint hotline for every distributor.
  static const String sharedHotline = '16999';

  final String id;
  final String name;
  final String nameBn;
  final String shortName;
  final String coverageAreaBn;
  final String hotline;
  final String noteBn;

  const DistributorCompany({
    required this.id,
    required this.name,
    required this.nameBn,
    required this.shortName,
    required this.coverageAreaBn,
    required this.hotline,
    required this.noteBn,
  });

  static const List<DistributorCompany> distributors = [
    DistributorCompany(
      id: 'desco',
      name: 'Dhaka Electric Supply Company Limited',
      nameBn: 'ঢাকা ইলেকট্রিক সাপ্লাই কোম্পানি (ডেসকো)',
      shortName: 'DESCO',
      coverageAreaBn: 'মিরপুর, উত্তরা, গুলশান, বনানী, বারিধারা, উত্তর বাড্ডা ও টঙ্গী',
      hotline: '16120',
      noteBn: 'বিইআরসির ঠিক করা একই রেট এখানেও চলে।',
    ),
    DistributorCompany(
      id: 'dpdc',
      name: 'Dhaka Power Distribution Company Limited',
      nameBn: 'ঢাকা পাওয়ার ডিস্ট্রিবিউশন কোম্পানি (ডিপিডিসি)',
      shortName: 'DPDC',
      coverageAreaBn: 'ধানমন্ডি, মতিঝিল, পুরান ঢাকা, লালবাগ, মোহাম্মদপুর ও নারায়ণগঞ্জ',
      hotline: '16116',
      noteBn: 'পোস্টপেইড আর প্রিপেইড, দুই মিটারেই একই সরকারি রেট।',
    ),
    DistributorCompany(
      id: 'breb',
      name: 'Bangladesh Rural Electrification Board',
      nameBn: 'বাংলাদেশ পল্লী বিদ্যুতায়ন বোর্ড (পল্লী বিদ্যুৎ)',
      shortName: 'BREB / পল্লী বিদ্যুৎ',
      coverageAreaBn: 'সারা দেশের গ্রাম ও উপজেলা এলাকা',
      hotline: '16899',
      noteBn: 'মিটার ও সার্ভিস চার্জ সমিতিভেদে একটু আলাদা হতে পারে।',
    ),
    DistributorCompany(
      id: 'bpdb',
      name: 'Bangladesh Power Development Board',
      nameBn: 'বাংলাদেশ বিদ্যুৎ উন্নয়ন বোর্ড (বিপিডিবি)',
      shortName: 'BPDB / পিডিবি',
      coverageAreaBn: 'চট্টগ্রাম, ময়মনসিংহ, সিলেট, কুমিল্লা ও শহরাঞ্চল',
      hotline: '16200',
      noteBn: 'বিদ্যুৎ উন্নয়ন বোর্ড যেসব এলাকায় বিদ্যুৎ দেয়।',
    ),
    DistributorCompany(
      id: 'nesco',
      name: 'Northern Electricity Supply Company PLC',
      nameBn: 'নর্দান ইলেকট্রিসিটি সাপ্লাই কোম্পানি (নেসকো)',
      shortName: 'NESCO',
      coverageAreaBn: 'রাজশাহী ও রংপুর বিভাগের শহরাঞ্চল',
      hotline: '16603',
      noteBn: 'উত্তরবঙ্গের শহরগুলোতে বিদ্যুৎ দেয়।',
    ),
    DistributorCompany(
      id: 'wzpdcl',
      name: 'West Zone Power Distribution Company PLC',
      nameBn: 'ওয়েস্ট জোন পাওয়ার ডিস্ট্রিবিউশন কোম্পানি (ওজোপাডিকো)',
      shortName: 'WZPDCL',
      coverageAreaBn: 'খুলনা, বরিশাল ও বৃহত্তর ফরিদপুর অঞ্চল',
      hotline: '16117',
      noteBn: 'দক্ষিণ-পশ্চিমের ২১টি জেলার শহরে বিদ্যুৎ দেয়।',
    ),
  ];
}
