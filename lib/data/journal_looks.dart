class JournalLook {
  final String id;
  final String number;
  final String title;
  final String subtitle;
  final String stylingNote;
  final String heroProductId;
  final List<String> productIds;
  final String customCoverImageUrl;

  const JournalLook({
    required this.id,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.stylingNote,
    required this.heroProductId,
    required this.productIds,
    this.customCoverImageUrl = '',
  });
}

const List<JournalLook> sirrahJournalLooks = [
  JournalLook(
    id: 'look_01',
    number: 'LOOK 01',
    title: 'QUIET LUXURY STOLE & COAT',
    subtitle: 'LONGLINE OVERCOAT • MINK-TAUPE FAUX FUR',
    stylingNote:
        'Drape the plush mink-taupe faux-fur stole cleanly over PRAIRIE’s fluid, calf-grazing black overcoat for effortless winter tailoring.',
    heroProductId: 'sirrah_045',
    productIds: ['sirrah_045', 'sirrah_013', 'sirrah_054'],
    customCoverImageUrl:
        'https://res.cloudinary.com/h22bqxiq/image/upload/v1795803192/look_03.png',
  ),
  JournalLook(
    id: 'look_02',
    number: 'LOOK 02',
    title: 'PLAID CHECK & TAILORED WOOL',
    subtitle: 'COLORBLOCK SCARF • LONGLINE OVERCOAT',
    stylingNote:
        'Break up an all-black longline silhouette with charcoal, slate, and dusty-rose colorblock checks.',
    heroProductId: 'sirrah_048',
    productIds: ['sirrah_045', 'sirrah_048'],
    customCoverImageUrl:
        'https://res.cloudinary.com/h22bqxiq/image/upload/v1795803158/look1.png',
  ),
  JournalLook(
    id: 'look_03',
    number: 'LOOK 03',
    title: 'HARRINGTON LEATHER & CREAM RIB',
    subtitle: 'OVERSIZED BOMBER • SATIN-TRIMMED KNIT',
    stylingNote:
        'Pair ZARA’s cream satin-placket mock-neck sweater underneath the oversized matte leather-look Harrington bomber for crisp off-duty contrast.',
    heroProductId: 'sirrah_037',
    productIds: ['sirrah_037', 'sirrah_035'],
    customCoverImageUrl:
        'https://res.cloudinary.com/h22bqxiq/image/upload/v1795803177/look2.png',
  ),
  JournalLook(
    id: 'look_04',
    number: 'LOOK 04',
    title: 'ARCHITECTURAL BOUCLÉ & LEATHER',
    subtitle: 'COLE BUXTON WOOL • HARRINGTON • FRINGE SCARF',
    stylingNote:
        'Made-in-England brushed grey bouclé layered with H&M’s eyelash-fringe black blanket scarf and the oversized leather-look Harrington.',
    heroProductId: 'sirrah_004',
    productIds: ['sirrah_004', 'sirrah_037', 'sirrah_047'],
    customCoverImageUrl:
        'https://res.cloudinary.com/h22bqxiq/image/upload/v1795803212/look_4.png',
  ),
];