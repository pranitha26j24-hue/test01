import '../models/models.dart';
import 'security_service.dart';

class SeedData {
  SeedData._();

  static List<UserProfile> users() {
    final adminSalt = 'NlAdminSalt2026A';
    final residentSalt = 'NlUserSalt2026B1';
    return [
      UserProfile(
        id: 'usr_admin',
        name: 'Priya Sundaram',
        email: 'admin@notilingo.org',
        phone: '+91 98401 11223',
        passwordHash: SecurityService.hashPassword('Admin@123', adminSalt),
        passwordSalt: adminSalt,
        preferredLanguage: 'en',
        role: 'admin',
        createdAt: '2026-12-01',
      ),
      UserProfile(
        id: 'usr_resident',
        name: 'Karthik Nair',
        email: 'karthik@notilingo.org',
        phone: '+91 98401 44556',
        passwordHash: SecurityService.hashPassword('Demo@123', residentSalt),
        passwordSalt: residentSalt,
        preferredLanguage: 'ta',
        role: 'resident',
        createdAt: '2026-12-10',
      ),
    ];
  }

  static List<CommunityNotice> notices() => const [
        CommunityNotice(
          id: 'nt_health_01',
          title: 'Free Community Health & Eye Checkup Camp',
          body:
              'Ward 14 Primary Health Centre invites all residents for a free general health, blood pressure, sugar test, and eye screening camp this Sunday from 8:30 AM to 2:00 PM at Green Park Community Hall. Senior citizens get priority tokens. Please bring your ID card.',
          category: 'Health',
          sourceLanguage: 'en',
          location: 'Green Park Community Hall',
          authorName: 'Ward 14 Health Committee',
          createdAt: '2026-12-24',
          isUrgent: true,
        ),
        CommunityNotice(
          id: 'nt_gov_02',
          title: 'Scheduled Water Pipeline Maintenance Notice',
          body:
              'Municipal water supply will be paused on Saturday from 9:00 AM to 4:00 PM in Anna Nagar East and Lakeview Street for pipeline valve replacement. Residents are requested to store adequate drinking water in advance. Mobile tanker support will be available near the library.',
          category: 'Government Announcements',
          sourceLanguage: 'en',
          location: 'Anna Nagar East',
          authorName: 'Municipal Water Board',
          createdAt: '2026-12-23',
          isUrgent: true,
        ),
        CommunityNotice(
          id: 'nt_edu_03',
          title: 'District Youth Scholarship Applications Open',
          body:
              'Students pursuing diploma, undergraduate, or vocational skill courses can apply for the 2027 District Community Scholarship before January 15. Submit marksheets and income certificates at the Neighbourhood Resource Centre between 10:00 AM and 5:00 PM.',
          category: 'Education',
          sourceLanguage: 'en',
          location: 'Neighbourhood Resource Centre',
          authorName: 'Education Welfare Cell',
          createdAt: '2026-12-22',
        ),
        CommunityNotice(
          id: 'nt_emp_04',
          title: 'Neighbourhood Job Fair & Resume Clinic',
          body:
              'Over 18 local employers from retail, IT support, logistics, and hospitality are hiring at the Town Square Civic Centre this Friday from 10:00 AM to 4:30 PM. Free resume printing and mock interview help are provided for first-time job seekers.',
          category: 'Employment',
          sourceLanguage: 'en',
          location: 'Town Square Civic Centre',
          authorName: 'Youth Employment Desk',
          createdAt: '2026-12-20',
        ),
        CommunityNotice(
          id: 'nt_evt_05',
          title: 'Annual Multicultural Lantern & Food Festival',
          body:
              'Join neighbours from across the district for music, folk dance, regional street food stalls, and children craft corners on Sunday evening from 5:00 PM to 9:00 PM at Riverside Park. Entry is free for all families.',
          category: 'Events',
          sourceLanguage: 'en',
          location: 'Riverside Park',
          authorName: 'Cultural Association',
          createdAt: '2026-12-19',
        ),
        CommunityNotice(
          id: 'nt_com_06',
          title: 'Weekend Tree Planting & Park Clean-Up Drive',
          body:
              'Help us plant 120 native shade saplings and clean the walking tracks around Lotus Lake this Saturday morning at 6:30 AM. Gloves, saplings, and breakfast refreshments will be provided to all volunteers.',
          category: 'Community Activities',
          sourceLanguage: 'en',
          location: 'Lotus Lake Walkway',
          authorName: 'Green Neighbours Club',
          createdAt: '2026-12-18',
        ),
      ];

  static List<NoticeTranslation> translations() => const [
        // Tamil translations
        NoticeTranslation(
          id: 'nt_health_01_ta',
          noticeId: 'nt_health_01',
          languageCode: 'ta',
          translatedTitle: 'இலவச சமூக மருத்துவ மற்றும் கண் பரிசோதனை முகாம்',
          translatedBody:
              'வார்டு 14 ஆரம்ப சுகாதார மையம் அனைத்து குடியிருப்பாளர்களையும் இந்த ஞாயிற்றுக்கிழமை காலை 8:30 முதல் மதியம் 2:00 மணி வரை கிரீன் பார்க் சமூக கூடத்தில் நடைபெறும் இலவச மருத்துவ, இரத்த அழுத்தம், சர்க்கரை மற்றும் கண் பரிசோதனை முகாமிற்கு அழைக்கிறது. மூத்த குடிமக்களுக்கு முன்னுரிமை டோக்கன்கள் வழங்கப்படும். அடையாள அட்டையை கொண்டு வரவும்.',
          verifiedByAdmin: true,
          updatedAt: '2026-12-24',
        ),
        NoticeTranslation(
          id: 'nt_gov_02_ta',
          noticeId: 'nt_gov_02',
          languageCode: 'ta',
          translatedTitle: 'குடிநீர் குழாய் பராமரிப்பு அறிவிப்பு',
          translatedBody:
              'குழாய் வால்வு மாற்றும் பணிக்காக சனிக்கிழமை காலை 9:00 முதல் மாலை 4:00 மணி வரை அண்ணா நகர் கிழக்கு மற்றும் லேக்வியூ தெருவில் குடிநீர் விநியோகம் நிறுத்தப்படும். குடியிருப்பாளர்கள் தேவையான குடிநீரை முன்கூட்டியே சேமித்து வைக்கவும். நூலகம் அருகே தண்ணீர் டேங்கர் வசதி இருக்கும்.',
          verifiedByAdmin: true,
          updatedAt: '2026-12-23',
        ),
        NoticeTranslation(
          id: 'nt_edu_03_ta',
          noticeId: 'nt_edu_03',
          languageCode: 'ta',
          translatedTitle: 'மாவட்ட இளைஞர் கல்வி உதவித்தொகை விண்ணப்பம்',
          translatedBody:
              'டிப்ளமோ, இளங்கலை மற்றும் தொழிற்கல்வி மாணவர்கள் ஜனவரி 15-க்குள் 2027 மாவட்ட சமூக உதவித்தொகைக்கு விண்ணப்பிக்கலாம். மதிப்பெண் சான்றிதழ் மற்றும் வருமான சான்றிதழை அக்கம் பக்க வள மையத்தில் காலை 10:00 முதல் மாலை 5:00 மணி வரை சமர்ப்பிக்கவும்.',
          verifiedByAdmin: true,
          updatedAt: '2026-12-22',
        ),
        // Hindi translations
        NoticeTranslation(
          id: 'nt_health_01_hi',
          noticeId: 'nt_health_01',
          languageCode: 'hi',
          translatedTitle: 'निःशुल्क सामुदायिक स्वास्थ्य एवं नेत्र जांच शिविर',
          translatedBody:
              'वार्ड 14 प्राथमिक स्वास्थ्य केंद्र सभी निवासियों को इस रविवार सुबह 8:30 से दोपहर 2:00 बजे तक ग्रीन पार्क सामुदायिक भवन में निःशुल्क स्वास्थ्य, रक्तचाप, शुगर और नेत्र जांच शिविर में आमंत्रित करता है। वरिष्ठ नागरिकों को प्राथमिकता टोकन दिए जाएंगे। कृपया अपना पहचान पत्र साथ लाएं।',
          verifiedByAdmin: true,
          updatedAt: '2026-12-24',
        ),
        NoticeTranslation(
          id: 'nt_gov_02_hi',
          noticeId: 'nt_gov_02',
          languageCode: 'hi',
          translatedTitle: 'पेयजल पाइपलाइन मरम्मत सूचना',
          translatedBody:
              'पाइपलाइन वाल्व बदलने के कारण शनिवार सुबह 9:00 से शाम 4:00 बजे तक अन्ना नगर ईस्ट और लेकव्यू स्ट्रीट में जल आपूर्ति बंद रहेगी। निवासियों से अनुरोध है कि पहले से पर्याप्त पानी जमा कर लें। पुस्तकालय के पास पानी का टैंकर उपलब्ध रहेगा।',
          verifiedByAdmin: true,
          updatedAt: '2026-12-23',
        ),
        NoticeTranslation(
          id: 'nt_emp_04_hi',
          noticeId: 'nt_emp_04',
          languageCode: 'hi',
          translatedTitle: 'सामुदायिक रोजगार मेला एवं रिज्यूमे क्लिनिक',
          translatedBody:
              'रिटेल, आईटी सपोर्ट, लॉजिस्टिक्स और हॉस्पिटैलिटी क्षेत्र के 18 से अधिक स्थानीय नियोक्ता इस शुक्रवार सुबह 10:00 से शाम 4:30 बजे तक टाउन स्क्वायर सिविक सेंटर में भर्ती कर रहे हैं। नए आवेदकों के लिए निःशुल्क रिज्यूमे प्रिंटिंग और मॉक इंटरव्यू उपलब्ध हैं।',
          verifiedByAdmin: true,
          updatedAt: '2026-12-20',
        ),
        // Malayalam translations
        NoticeTranslation(
          id: 'nt_health_01_ml',
          noticeId: 'nt_health_01',
          languageCode: 'ml',
          translatedTitle: 'സൗജന്യ കമ്മ്യൂണിറ്റി ആരോഗ്യ-നേത്ര പരിശോധന ക്യാമ്പ്',
          translatedBody:
              'വാർഡ് 14 പ്രാഥമിക ആരോഗ്യ കേന്ദ്രം ഈ ഞായറാഴ്ച രാവിലെ 8:30 മുതൽ ഉച്ചയ്ക്ക് 2:00 വരെ ഗ്രീൻ പാർക്ക് കമ്മ്യൂണിറ്റി ഹാളിൽ സൗജന്യ ആരോഗ്യ, രക്തസമ്മർദ്ദം, പ്രമേഹം, നേത്ര പരിശോധന ക്യാമ്പ് സംഘടിപ്പിക്കുന്നു. മുതിർന്ന പൗരന്മാർക്ക് മുൻഗണന ടോക്കണുകൾ നൽകും. തിരിച്ചറിയൽ കാർഡ് കൊണ്ടുവരുക.',
          verifiedByAdmin: true,
          updatedAt: '2026-12-24',
        ),
        NoticeTranslation(
          id: 'nt_edu_03_ml',
          noticeId: 'nt_edu_03',
          languageCode: 'ml',
          translatedTitle: 'ജില്ലാ യുവജന സ്കോളർഷിപ്പ് അപേക്ഷകൾ ക്ഷണിക്കുന്നു',
          translatedBody:
              'ഡിപ്ലോമ, ബിരുദം, തൊഴിൽപരമായ കോഴ്സുകൾ പഠിക്കുന്ന വിദ്യാർത്ഥികൾക്ക് ജനുവരി 15-നകം 2027 ജില്ലാ കമ്മ്യൂണിറ്റി സ്കോളർഷിപ്പിന് അപേക്ഷിക്കാം. മാർക്ക് ലിസ്റ്റും വരുമാന സർട്ടിഫിക്കറ്റും രാവിലെ 10:00 മുതൽ വൈകുന്നേരം 5:00 വരെ റിസോഴ്സ് സെന്ററിൽ സമർപ്പിക്കുക.',
          verifiedByAdmin: true,
          updatedAt: '2026-12-22',
        ),
        // Telugu translations
        NoticeTranslation(
          id: 'nt_health_01_te',
          noticeId: 'nt_health_01',
          languageCode: 'te',
          translatedTitle: 'ఉచిత సామాజిక ఆరోగ్య మరియు కంటి పరీక్ష శిబిరం',
          translatedBody:
              'వార్డ్ 14 ప్రాథమిక ఆరోగ్య కేంద్రం ఈ ఆదివారం ఉదయం 8:30 నుండి మధ్యాహ్నం 2:00 వరకు గ్రీన్ పార్క్ కమ్యూనిటీ హాల్‌లో ఉచిత ఆరోగ్య, బీపీ, షుగర్ మరియు కంటి పరీక్ష శిబిరాన్ని నిర్వహిస్తోంది. సీనియర్ సిటిజన్లకు ప్రాధాన్యత టోకెన్లు ఇవ్వబడతాయి. దయచేసి మీ గుర్తింపు కార్డు తీసుకురండి.',
          verifiedByAdmin: true,
          updatedAt: '2026-12-24',
        ),
        NoticeTranslation(
          id: 'nt_evt_05_te',
          noticeId: 'nt_evt_05',
          languageCode: 'te',
          translatedTitle: 'వార్షిక బహుళ సాంస్కృతిక దీప మరియు ఆహార పండుగ',
          translatedBody:
              'ఈ ఆదివారం సాయంత్రం 5:00 నుండి రాత్రి 9:00 వరకు రివర్‌సైడ్ పార్క్‌లో సంగీతం, జానపద నృత్యం, ప్రాంతీయ ఆహార స్టాల్స్ మరియు పిల్లల క్రాఫ్ట్ కార్నర్లతో జరుపుకునే పండుగలో కుటుంబంతో సహా పాల్గొనండి. ప్రవేశం ఉచితం.',
          verifiedByAdmin: true,
          updatedAt: '2026-12-19',
        ),
        // Kannada translation
        NoticeTranslation(
          id: 'nt_health_01_kn',
          noticeId: 'nt_health_01',
          languageCode: 'kn',
          translatedTitle: 'ಉಚಿತ ಸಮುದಾಯ ಆರೋಗ್ಯ ಮತ್ತು ಕಣ್ಣಿನ ತಪಾಸಣೆ ಶಿಬಿರ',
          translatedBody:
              'ವಾರ್ಡ್ 14 ಪ್ರಾಥಮಿಕ ಆರೋಗ್ಯ ಕೇಂದ್ರವು ಈ ಭಾನುವಾರ ಬೆಳಿಗ್ಗೆ 8:30 ರಿಂದ ಮಧ್ಯಾಹ್ನ 2:00 ರವರೆಗೆ ಗ್ರೀನ್ ಪಾರ್ಕ್ ಸಮುದಾಯ ಭವನದಲ್ಲಿ ಉಚಿತ ಆರೋಗ್ಯ ಮತ್ತು ಕಣ್ಣಿನ ತಪಾಸಣೆ ಶಿಬಿರವನ್ನು ಆಯೋಜಿಸಿದೆ. ಹಿರಿಯ ನಾಗರಿಕರಿಗೆ ಆದ್ಯತೆ ನೀಡಲಾಗುತ್ತದೆ. ಗುರುತಿನ ಚೀಟಿಯನ್ನು ತರಲು ವಿನಂತಿ.',
          verifiedByAdmin: true,
          updatedAt: '2026-12-24',
        ),
        // Bengali translation
        NoticeTranslation(
          id: 'nt_health_01_bn',
          noticeId: 'nt_health_01',
          languageCode: 'bn',
          translatedTitle: 'বিনামূল্যে কমিউনিটি স্বাস্থ্য ও চক্ষু পরীক্ষা শিবির',
          translatedBody:
              'ওয়ার্ড ১৪ প্রাথমিক স্বাস্থ্য কেন্দ্র এই রবিবার সকাল ৮:৩০ থেকে দুপুর ২:০০ পর্যন্ত গ্রিন পার্ক কমিউনিটি হলে বিনামূল্যে স্বাস্থ্য, রক্তচাপ, সুগার ও চক্ষু পরীক্ষা শিবিরের আয়োজন করেছে। প্রবীণ নাগরিকদের অগ্রাধিকার টোকেন দেওয়া হবে। অনুগ্রহ করে পরিচয়পত্র সঙ্গে আনুন।',
          verifiedByAdmin: true,
          updatedAt: '2026-12-24',
        ),
        // Marathi translation
        NoticeTranslation(
          id: 'nt_health_01_mr',
          noticeId: 'nt_health_01',
          languageCode: 'mr',
          translatedTitle: 'मोफत समुदाय आरोग्य आणि नेत्र तपासणी शिबीर',
          translatedBody:
              'प्रभाग १४ प्राथमिक आरोग्य केंद्राच्या वतीने या रविवारी सकाळी ८:३० ते दुपारी २:०० वाजेपर्यंत ग्रीन पार्क सामुदायिक सभागृहात मोफत आरोग्य, रक्तदाब, शुगर आणि नेत्र तपासणी शिबीर आयोजित केले आहे. ज्येष्ठ नागरिकांना प्राधान्य दिले जाईल. कृपया ओळखपत्र सोबत आणावे.',
          verifiedByAdmin: true,
          updatedAt: '2026-12-24',
        ),
      ];

  static List<CommunityClass> classes() => const [
        CommunityClass(
          id: 'cls_comp_01',
          title: 'Digital Literacy & Basic Computer Skills',
          description:
              'Hands-on beginner course covering smartphones, email, online government portals, spreadsheets, and safe internet habits for seniors and homemakers.',
          category: 'Computer Training',
          instructorName: 'Arjun Menon',
          instructorBio: 'Software educator with 9 years of community digital-inclusion mentoring.',
          instructorContact: 'arjun.menon@notilingo.org | +91 98402 10011',
          location: 'Neighbourhood Resource Centre',
          languageCode: 'en',
          fee: 0,
          schedule: 'Mon & Wed • 6:00 PM – 7:30 PM',
          startDate: '2027-01-04',
          totalSeats: 24,
          availableSeats: 9,
        ),
        CommunityClass(
          id: 'cls_lang_02',
          title: 'Spoken Tamil for Beginners',
          description:
              'Friendly conversational workshop focused on everyday greetings, market phrases, reading signs, and communicating with neighbours.',
          category: 'Language Learning',
          instructorName: 'Meenakshi Iyer',
          instructorBio: 'Bilingual language teacher and volunteer translator for Ward 14.',
          instructorContact: 'meenakshi@notilingo.org | +91 98402 20022',
          location: 'Green Park Community Hall',
          languageCode: 'ta',
          fee: 150,
          schedule: 'Tue & Thu • 5:30 PM – 7:00 PM',
          startDate: '2027-01-06',
          totalSeats: 20,
          availableSeats: 6,
        ),
        CommunityClass(
          id: 'cls_cook_03',
          title: 'Healthy South Indian Home Cooking',
          description:
              'Learn nutritious millet breakfasts, quick lunchbox recipes, fermentation tips, and budget-friendly family meal planning.',
          category: 'Cooking',
          instructorName: 'Lakshmi Krishnan',
          instructorBio: 'Community nutritionist and culinary workshop leader.',
          instructorContact: 'lakshmi.k@notilingo.org | +91 98402 30033',
          location: 'Civic Kitchen Studio',
          languageCode: 'ta',
          fee: 300,
          schedule: 'Saturday • 10:00 AM – 12:30 PM',
          startDate: '2027-01-09',
          totalSeats: 16,
          availableSeats: 5,
        ),
        CommunityClass(
          id: 'cls_art_04',
          title: 'Watercolour & Traditional Kolam Art',
          description:
              'Relaxing weekend art class blending modern watercolour sketching with geometric floor-art patterns passed down through generations.',
          category: 'Arts',
          instructorName: 'Divya Reddy',
          instructorBio: 'Illustrator and visual arts facilitator for youth and adults.',
          instructorContact: 'divya.r@notilingo.org | +91 98402 40044',
          location: 'Town Square Art Room',
          languageCode: 'te',
          fee: 200,
          schedule: 'Sunday • 4:00 PM – 6:00 PM',
          startDate: '2027-01-10',
          totalSeats: 18,
          availableSeats: 11,
        ),
        CommunityClass(
          id: 'cls_mus_05',
          title: 'Evening Carnatic & Folk Vocal Music',
          description:
              'Build rhythm, breath control, and melody confidence through group singing sessions welcoming complete beginners and returning singers.',
          category: 'Music',
          instructorName: 'Raghavendra Rao',
          instructorBio: 'Performer and vocal coach teaching community choirs for 12 years.',
          instructorContact: 'raghav@notilingo.org | +91 98402 50055',
          location: 'Riverside Pavilion',
          languageCode: 'kn',
          fee: 250,
          schedule: 'Tue & Fri • 6:30 PM – 7:45 PM',
          startDate: '2027-01-08',
          totalSeats: 20,
          availableSeats: 8,
        ),
        CommunityClass(
          id: 'cls_dan_06',
          title: 'Community Folk Dance & Fitness',
          description:
              'High-energy cultural dance class designed for fun cardio, coordination, and community celebration preparation. All ages welcome.',
          category: 'Dance',
          instructorName: 'Ananya Chatterjee',
          instructorBio: 'Choreographer specializing in inclusive regional folk styles.',
          instructorContact: 'ananya.c@notilingo.org | +91 98402 60066',
          location: 'Riverside Park Amphitheatre',
          languageCode: 'hi',
          fee: 100,
          schedule: 'Sat & Sun • 7:00 AM – 8:00 AM',
          startDate: '2027-01-09',
          totalSeats: 30,
          availableSeats: 14,
        ),
        CommunityClass(
          id: 'cls_skl_07',
          title: 'Tailoring, Repair & Home Entrepreneurship',
          description:
              'Practical skill-development workshop on garment alterations, sewing machine care, pricing, and launching a small neighbourhood service.',
          category: 'Skill Development',
          instructorName: 'Shabana Begum',
          instructorBio: 'Master tailor and women-enterprise mentor with 15 years of experience.',
          instructorContact: 'shabana@notilingo.org | +91 98402 70077',
          location: 'Anna Nagar East Skill Hub',
          languageCode: 'hi',
          fee: 0,
          schedule: 'Mon, Wed & Fri • 2:00 PM – 4:00 PM',
          startDate: '2027-01-11',
          totalSeats: 15,
          availableSeats: 4,
        ),
      ];

  static List<ClassRegistration> registrations() => const [
        ClassRegistration(
          id: 'reg_seed_01',
          userId: 'usr_resident',
          classId: 'cls_comp_01',
          classTitle: 'Digital Literacy & Basic Computer Skills',
          studentName: 'Karthik Nair',
          contactPhone: '+91 98401 44556',
          contactEmail: 'karthik@notilingo.org',
          notes: 'Interested in online bill payments and Excel basics.',
          registrationDate: '2026-12-20',
          status: 'Confirmed',
          activityLog: 'Registered on 2026-12-20 • Seat confirmed • Reminder set',
        ),
        ClassRegistration(
          id: 'reg_seed_02',
          userId: 'usr_resident',
          classId: 'cls_lang_02',
          classTitle: 'Spoken Tamil for Beginners',
          studentName: 'Karthik Nair',
          contactPhone: '+91 98401 44556',
          contactEmail: 'karthik@notilingo.org',
          notes: 'Would love audio practice sheets.',
          registrationDate: '2026-12-05',
          status: 'Attended',
          activityLog: 'Registered on 2026-12-05 • Attended orientation session',
        ),
      ];

  static List<AppNotification> notifications() => const [
        AppNotification(
          id: 'nf_01',
          title: 'Urgent Notice: Free Health & Eye Camp',
          body:
              'Sunday 8:30 AM at Green Park Community Hall. Tap to translate and hear it read aloud in your language.',
          type: 'notice',
          createdAt: '2026-12-24 09:15',
          isRead: false,
          targetId: 'nt_health_01',
        ),
        AppNotification(
          id: 'nf_02',
          title: 'Registration Confirmed',
          body:
              'Your seat for Digital Literacy & Basic Computer Skills (starts Jan 4) is confirmed.',
          type: 'registration',
          createdAt: '2026-12-20 14:20',
          isRead: false,
          targetId: 'cls_comp_01',
        ),
        AppNotification(
          id: 'nf_03',
          title: 'Schedule Update: Water Maintenance',
          body:
              'Water supply in Anna Nagar East will pause Saturday 9 AM – 4 PM. Tankers available near the library.',
          type: 'schedule',
          createdAt: '2026-12-23 18:00',
          isRead: true,
          targetId: 'nt_gov_02',
        ),
        AppNotification(
          id: 'nf_04',
          title: 'Upcoming Class Reminder',
          body:
              'Spoken Tamil for Beginners begins soon at Green Park Community Hall (Tue & Thu 5:30 PM).',
          type: 'class',
          createdAt: '2026-12-22 10:30',
          isRead: true,
          targetId: 'cls_lang_02',
        ),
      ];

  static List<DiscussionPost> discussions() => const [
        DiscussionPost(
          id: 'dsc_01',
          authorId: 'usr_resident',
          authorName: 'Karthik Nair',
          topic: 'Notices',
          title: 'Where is the tanker parked on Saturday morning?',
          body:
              'For the Anna Nagar East water maintenance notice, will the mobile tanker stay right beside the public library gate or inside the playground?',
          likes: 7,
          likedByMe: false,
          createdAt: '2026-12-23',
        ),
        DiscussionPost(
          id: 'dsc_02',
          authorId: 'usr_admin',
          authorName: 'Priya Sundaram',
          topic: 'Classes',
          title: 'Volunteers welcome for Tamil & Hindi reading circles',
          body:
              'If you speak Tamil, Hindi, Malayalam, or Telugu and can spare 30 minutes a week to help seniors understand printed notices, drop a reply below!',
          likes: 14,
          likedByMe: true,
          createdAt: '2026-12-21',
        ),
      ];

  static List<DiscussionReply> replies() => const [
        DiscussionReply(
          id: 'rep_01',
          discussionId: 'dsc_01',
          authorName: 'Priya Sundaram',
          body:
              'The Municipal Water Board confirmed the tanker will park at the main public library gate starting at 9:30 AM.',
          createdAt: '2026-12-23',
        ),
        DiscussionReply(
          id: 'rep_02',
          discussionId: 'dsc_02',
          authorName: 'Karthik Nair',
          body:
              'Count me in for Saturday mornings! I can help translate notices into Malayalam and Tamil.',
          createdAt: '2026-12-22',
        ),
      ];
}
