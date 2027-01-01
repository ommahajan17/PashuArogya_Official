import type { StatusBadgeVariant } from '../../components/StatusBadge'

export type VerificationTabId = 'veterinarians' | 'goshalas'

export type VerificationStatus =
  | 'Pending'
  | 'Under Review'
  | 'More Info Requested'
  | 'Verified'
  | 'Rejected'

export type DocumentCheckStatus = 'Submitted' | 'Checked' | 'Needs Re-upload'

export interface VerificationDocument {
  id: string
  title: string
  referenceCode: string
  fileName: string
  submittedDate: string
  status: DocumentCheckStatus
}

export interface VerificationHistoryEntry {
  id: string
  timestamp: string
  actor: string
  status: VerificationStatus
  note: string
}

export interface VerificationDetailPair {
  label: string
  value: string
  mono?: boolean
  full?: boolean
}

export interface VeterinarianProfileDetails {
  gender: string
  experience: string
  languagesSpoken: string
  qualification: string
  university: string
  graduationYear: string
  specialization: string
  councilName: string
  councilRegistrationNumber: string
  registrationValidUntil: string
  certificateTitle: string
  certificateFileName: string
  certificateIssuedDate: string
  certificateIssuingAuthority: string
  certificateStatus: DocumentCheckStatus
  clinicName: string
  clinicType: string
  clinicAddress: string
  city: string
  state: string
  pinCode: string
  consultationHours: string
  emergencyAvailability: string
}

export interface GoshalaProfileDetails {
  establishedYear: string
  organizationType: string
  shelterAddress: string
  city: string
  state: string
  pinCode: string
  trusteeName: string
  trusteeRole: string
  trusteePhone: string
  trusteeIdProof: string
  totalTrustees: string
  trustRegistrationNumber: string
  trustRegistrationAuthority: string
  trustRegistrationDate: string
  awbiApplicable: boolean
  awbiRegistrationNumber?: string
  awbiStatus: string
  stateWelfareBoard: string
  landOwnershipType: string
  totalLandArea: string
  landDocumentTitle: string
  landDocumentRef: string
  landDocumentFileName: string
  landDocumentDate: string
  landDocumentStatus: DocumentCheckStatus
  currentCattleCount: number
  maxCapacity: number
  coveredShedCount: number
  quarantineBayCapacity: number
  waterAndFodderStorage: string
  veterinarySupport: string
  ambulanceAvailable: string
}

export interface VerificationRequestRecord {
  id: string
  category: VerificationTabId
  applicantName: string
  referenceNumber: string
  primarySummary: string
  secondarySummary: string
  location: string
  email: string
  phone: string
  submittedDate: string
  status: VerificationStatus
  requestedDocuments?: readonly string[]
  rejectionReason?: string
  veterinarianProfile?: VeterinarianProfileDetails
  goshalaProfile?: GoshalaProfileDetails
  documents: readonly VerificationDocument[]
  details: readonly VerificationDetailPair[]
  history: readonly VerificationHistoryEntry[]
}

export const VERIFICATION_STATUS_OPTIONS: readonly VerificationStatus[] = [
  'Pending',
  'Under Review',
  'More Info Requested',
  'Verified',
  'Rejected',
]

export const ADDITIONAL_DOCUMENT_OPTIONS: Readonly<
  Record<VerificationTabId, readonly string[]>
> = {
  veterinarians: [
    'Valid State Veterinary Council Registration Certificate',
    'Active Council Renewal Receipt',
    'B.V.Sc & A.H. / M.V.Sc Degree Certificate',
    'Clinic Registration & Address Proof',
    'Government-Issued Practitioner Photo ID',
  ],
  goshalas: [
    'Signed Public Trust / Society Registration Deed',
    'AWBI Recognition or State Gau Seva Board Certificate',
    'Land Ownership (7/12 / Patta) or Registered Lease Deed',
    'Trustee Identity & Authorization Letter',
    'Veterinary Tie-Up / Shelter Inspection Report',
  ],
}

export const REJECTION_REASON_PRESETS: Readonly<
  Record<VerificationTabId, readonly string[]>
> = {
  veterinarians: [
    'Veterinary council registration certificate is expired',
    'Council registration number could not be matched with degree',
    'Incomplete clinic registration or degree proof',
  ],
  goshalas: [
    'Unsigned or unverified trust / society registration copy',
    'Land ownership or lease documentation is incomplete',
    'Welfare board / AWBI certificate details are mismatched',
  ],
}

export function getVerificationStatusVariant(
  status: VerificationStatus
): StatusBadgeVariant {
  switch (status) {
    case 'Verified':
      return 'success'
    case 'Pending':
      return 'warning'
    case 'Under Review':
    case 'More Info Requested':
      return 'info'
    case 'Rejected':
      return 'danger'
  }
}

export function getDocumentStatusVariant(
  status: DocumentCheckStatus
): StatusBadgeVariant {
  switch (status) {
    case 'Checked':
      return 'success'
    case 'Submitted':
      return 'info'
    case 'Needs Re-upload':
      return 'warning'
  }
}

/**
 * Fictional frontend-only sample verification queue records for UI review.
 * No live KYC records, government IDs, or backend verification APIs are connected.
 */
export const INITIAL_VERIFICATION_REQUESTS: readonly VerificationRequestRecord[] =
  [
    // =========================================================================
    // VETERINARIANS (8 Sample Records)
    // =========================================================================
    {
      id: 'VRF-VET-201',
      category: 'veterinarians',
      applicantName: 'Dr. Harshvardhan Patel',
      referenceNumber: 'GSVC-2019-06312',
      primarySummary: 'Dairy Herd Fertility & Preventive Care',
      secondarySummary: 'Anand Rural Veterinary Centre',
      location: 'Anand, Gujarat',
      email: 'harsh.patel.vet.demo@example.com',
      phone: '+91 98250 33109',
      submittedDate: '17 Apr 2026',
      status: 'Pending',
      veterinarianProfile: {
        gender: 'Male',
        experience: '6 years',
        languagesSpoken: 'Gujarati, Hindi, English',
        qualification: 'B.V.Sc & A.H.',
        university: 'Anand Agricultural University (AAU)',
        graduationYear: '2019',
        specialization: 'Dairy Herd Fertility & Preventive Care',
        councilName: 'Gujarat State Veterinary Council (GSVC)',
        councilRegistrationNumber: 'GSVC-2019-06312',
        registrationValidUntil: '31 Mar 2029',
        certificateTitle: 'State Veterinary Council Registration Certificate',
        certificateFileName: 'gsvc_registration_cert.pdf',
        certificateIssuedDate: '14 Jun 2019',
        certificateIssuingAuthority: 'Gujarat State Veterinary Council, Gandhinagar',
        certificateStatus: 'Submitted',
        clinicName: 'Anand Rural Veterinary Centre',
        clinicType: 'Private Livestock Clinic & Field Unit',
        clinicAddress: 'Shop 4â€“5, Amul Dairy Road, Near Krishi Bhavan',
        city: 'Anand',
        state: 'Gujarat',
        pinCode: '388001',
        consultationHours: 'Monâ€“Sat, 09:00 AM â€“ 06:30 PM',
        emergencyAvailability: 'On-call farm visits within 25 km',
      },
      documents: [
        {
          id: 'DOC-V201-1',
          title: 'State Veterinary Council Certificate',
          referenceCode: 'GSVC-2019-06312',
          fileName: 'gsvc_registration_cert.pdf',
          submittedDate: '17 Apr 2026',
          status: 'Submitted',
        },
        {
          id: 'DOC-V201-2',
          title: 'B.V.Sc & A.H. Degree Certificate',
          referenceCode: 'AAU-BVSC-2019-412',
          fileName: 'bvsc_degree_certificate.pdf',
          submittedDate: '17 Apr 2026',
          status: 'Submitted',
        },
        {
          id: 'DOC-V201-3',
          title: 'Clinic Practice Address Proof',
          referenceCode: 'CLN-ANAND-092',
          fileName: 'clinic_registration_slip.pdf',
          submittedDate: '17 Apr 2026',
          status: 'Submitted',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-VET-201', mono: true },
        { label: 'Council Registration No.', value: 'GSVC-2019-06312', mono: true },
        { label: 'Qualification', value: 'B.V.Sc & A.H.' },
        { label: 'Specialization', value: 'Dairy Herd Fertility & Preventive Care' },
        { label: 'Clinic / Practice', value: 'Anand Rural Veterinary Centre' },
        { label: 'Experience', value: '6 years' },
        { label: 'Phone', value: '+91 98250 33109', mono: true },
        { label: 'Email', value: 'harsh.patel.vet.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-V201-1',
          timestamp: '17 Apr 2026, 10:15 AM',
          actor: 'Veterinarian Onboarding Portal',
          status: 'Pending',
          note: 'Uploaded degree, GSVC registration, and clinic proof for review.',
        },
      ],
    },
    {
      id: 'VRF-VET-202',
      category: 'veterinarians',
      applicantName: 'Dr. Kavita Kulkarni',
      referenceNumber: 'MSVC-2020-07419',
      primarySummary: 'Small Ruminant & Goat Medicine',
      secondarySummary: 'Deccan Animal Health Clinic',
      location: 'Nashik, Maharashtra',
      email: 'kavita.kulkarni.demo@example.com',
      phone: '+91 98231 44120',
      submittedDate: '16 Apr 2026',
      status: 'Under Review',
      veterinarianProfile: {
        gender: 'Female',
        experience: '5 years',
        languagesSpoken: 'Marathi, Hindi, English',
        qualification: 'B.V.Sc & A.H., M.V.Sc (Medicine)',
        university: 'Maharashtra Animal & Fishery Sciences University (MAFSU)',
        graduationYear: '2020',
        specialization: 'Small Ruminant & Goat Medicine',
        councilName: 'Maharashtra State Veterinary Council (MSVC)',
        councilRegistrationNumber: 'MSVC-2020-07419',
        registrationValidUntil: '31 Dec 2028',
        certificateTitle: 'Maharashtra State Vet Council Registration Certificate',
        certificateFileName: 'msvc_license_2020.pdf',
        certificateIssuedDate: '22 Aug 2020',
        certificateIssuingAuthority: 'Maharashtra State Veterinary Council, Nagpur',
        certificateStatus: 'Checked',
        clinicName: 'Deccan Animal Health Clinic',
        clinicType: 'Ruminant & Companion Care Clinic',
        clinicAddress: '18 Gangapur Road, Opposite Krishi Utpanna Bazar',
        city: 'Nashik',
        state: 'Maharashtra',
        pinCode: '422005',
        consultationHours: 'Monâ€“Sat, 09:30 AM â€“ 07:00 PM',
        emergencyAvailability: 'Emergency triage & tele-consult available',
      },
      documents: [
        {
          id: 'DOC-V202-1',
          title: 'Maharashtra State Vet Council License',
          referenceCode: 'MSVC-2020-07419',
          fileName: 'msvc_license_2020.pdf',
          submittedDate: '16 Apr 2026',
          status: 'Checked',
        },
        {
          id: 'DOC-V202-2',
          title: 'M.V.Sc (Medicine) Transcript',
          referenceCode: 'MAFSU-MVSC-2020',
          fileName: 'mafsu_mvsc_degree.pdf',
          submittedDate: '16 Apr 2026',
          status: 'Submitted',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-VET-202', mono: true },
        { label: 'Council Registration No.', value: 'MSVC-2020-07419', mono: true },
        { label: 'Qualification', value: 'B.V.Sc & A.H., M.V.Sc (Medicine)' },
        { label: 'Specialization', value: 'Small Ruminant & Goat Medicine' },
        { label: 'Clinic / Practice', value: 'Deccan Animal Health Clinic' },
        { label: 'Experience', value: '5 years' },
        { label: 'Phone', value: '+91 98231 44120', mono: true },
        { label: 'Email', value: 'kavita.kulkarni.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-V202-1',
          timestamp: '16 Apr 2026, 09:00 AM',
          actor: 'Veterinarian Onboarding Portal',
          status: 'Pending',
          note: 'Credentials uploaded for verification.',
        },
        {
          id: 'HIS-V202-2',
          timestamp: '17 Apr 2026, 11:25 AM',
          actor: 'Credential Compliance Officer',
          status: 'Under Review',
          note: 'MSVC council number matched; verifying postgraduate degree certificate.',
        },
      ],
    },
    {
      id: 'VRF-VET-203',
      category: 'veterinarians',
      applicantName: 'Dr. Ananya Deshmukh',
      referenceNumber: 'MSVC-2016-04128',
      primarySummary: 'Bovine Medicine & Herd Health',
      secondarySummary: 'Sahyadri Livestock Care Clinic',
      location: 'Pune, Maharashtra',
      email: 'ananya.deshmukh.demo@example.com',
      phone: '+91 98230 11001',
      submittedDate: '12 Jan 2026',
      status: 'Verified',
      veterinarianProfile: {
        gender: 'Female',
        experience: '9 years',
        languagesSpoken: 'Marathi, Hindi, English',
        qualification: 'B.V.Sc & A.H., M.V.Sc (Medicine)',
        university: 'Maharashtra Animal & Fishery Sciences University (MAFSU)',
        graduationYear: '2016',
        specialization: 'Bovine Medicine & Herd Health',
        councilName: 'Maharashtra State Veterinary Council (MSVC)',
        councilRegistrationNumber: 'MSVC-2016-04128',
        registrationValidUntil: '31 Mar 2030',
        certificateTitle: 'State Veterinary Council Registration Certificate',
        certificateFileName: 'ananya_msvc_cert.pdf',
        certificateIssuedDate: '19 Jul 2016',
        certificateIssuingAuthority: 'Maharashtra State Veterinary Council, Nagpur',
        certificateStatus: 'Checked',
        clinicName: 'Sahyadri Livestock Care Clinic',
        clinicType: 'Bovine Specialty Polyclinic',
        clinicAddress: 'Plot 21, Pune-Satara Road, Katraj Dairy Junction',
        city: 'Pune',
        state: 'Maharashtra',
        pinCode: '411046',
        consultationHours: 'Monâ€“Sat, 08:30 AM â€“ 06:00 PM',
        emergencyAvailability: '24/7 emergency dairy herd escalation',
      },
      documents: [
        {
          id: 'DOC-V203-1',
          title: 'State Veterinary Council Certificate',
          referenceCode: 'MSVC-2016-04128',
          fileName: 'ananya_msvc_cert.pdf',
          submittedDate: '12 Jan 2026',
          status: 'Checked',
        },
        {
          id: 'DOC-V203-2',
          title: 'B.V.Sc & M.V.Sc Degree Certificates',
          referenceCode: 'MAFSU-2016-112',
          fileName: 'ananya_degrees.pdf',
          submittedDate: '12 Jan 2026',
          status: 'Checked',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-VET-203', mono: true },
        { label: 'Council Registration No.', value: 'MSVC-2016-04128', mono: true },
        { label: 'Qualification', value: 'B.V.Sc & A.H., M.V.Sc (Medicine)' },
        { label: 'Specialization', value: 'Bovine Medicine & Herd Health' },
        { label: 'Clinic / Practice', value: 'Sahyadri Livestock Care Clinic' },
        { label: 'Experience', value: '9 years' },
        { label: 'Phone', value: '+91 98230 11001', mono: true },
        { label: 'Email', value: 'ananya.deshmukh.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-V203-1',
          timestamp: '12 Jan 2026, 02:00 PM',
          actor: 'Veterinarian Onboarding Portal',
          status: 'Pending',
          note: 'Submitted veterinary license documents.',
        },
        {
          id: 'HIS-V203-2',
          timestamp: '13 Jan 2026, 10:45 AM',
          actor: 'Platform Admin',
          status: 'Verified',
          note: 'Council registration and degrees approved.',
        },
      ],
    },
    {
      id: 'VRF-VET-204',
      category: 'veterinarians',
      applicantName: 'Dr. Naveen Reddy',
      referenceNumber: 'TSVC-2021-05892',
      primarySummary: 'Emergency Livestock Triage & Surgery',
      secondarySummary: 'Deccan Pashu Seva Hospital',
      location: 'Warangal, Telangana',
      email: 'naveen.reddy.demo@example.com',
      phone: '+91 98480 22914',
      submittedDate: '18 Apr 2026',
      status: 'Pending',
      veterinarianProfile: {
        gender: 'Male',
        experience: '4 years',
        languagesSpoken: 'Telugu, Hindi, English',
        qualification: 'B.V.Sc & A.H.',
        university: 'P.V. Narsimha Rao Telangana Veterinary University (PVNRTVU)',
        graduationYear: '2021',
        specialization: 'Emergency Livestock Triage & Surgery',
        councilName: 'Telangana State Veterinary Council (TSVC)',
        councilRegistrationNumber: 'TSVC-2021-05892',
        registrationValidUntil: '30 Jun 2029',
        certificateTitle: 'Telangana Vet Council Registration Certificate',
        certificateFileName: 'tsvc_council_id.pdf',
        certificateIssuedDate: '05 Sep 2021',
        certificateIssuingAuthority: 'Telangana State Veterinary Council, Hyderabad',
        certificateStatus: 'Submitted',
        clinicName: 'Deccan Pashu Seva Hospital',
        clinicType: 'Surgical & Emergency Veterinary Hospital',
        clinicAddress: 'H.No. 4-2-118, Hunter Road, Hanamkonda',
        city: 'Warangal',
        state: 'Telangana',
        pinCode: '506001',
        consultationHours: 'Monâ€“Sun, 08:00 AM â€“ 08:00 PM',
        emergencyAvailability: '24/7 trauma & dystocia emergency unit',
      },
      documents: [
        {
          id: 'DOC-V204-1',
          title: 'Telangana Vet Council Registration',
          referenceCode: 'TSVC-2021-05892',
          fileName: 'tsvc_council_id.pdf',
          submittedDate: '18 Apr 2026',
          status: 'Submitted',
        },
        {
          id: 'DOC-V204-2',
          title: 'B.V.Sc & A.H. Degree Certificate',
          referenceCode: 'PVNRTVU-2021-304',
          fileName: 'pvnrtvu_degree.pdf',
          submittedDate: '18 Apr 2026',
          status: 'Submitted',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-VET-204', mono: true },
        { label: 'Council Registration No.', value: 'TSVC-2021-05892', mono: true },
        { label: 'Qualification', value: 'B.V.Sc & A.H.' },
        { label: 'Specialization', value: 'Emergency Livestock Triage & Surgery' },
        { label: 'Clinic / Practice', value: 'Deccan Pashu Seva Hospital' },
        { label: 'Experience', value: '4 years' },
        { label: 'Phone', value: '+91 98480 22914', mono: true },
        { label: 'Email', value: 'naveen.reddy.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-V204-1',
          timestamp: '18 Apr 2026, 08:20 AM',
          actor: 'Veterinarian Onboarding Portal',
          status: 'Pending',
          note: 'New practitioner verification submitted.',
        },
      ],
    },
    {
      id: 'VRF-VET-205',
      category: 'veterinarians',
      applicantName: 'Dr. Rameshwar Tiwari',
      referenceNumber: 'UPSVC-2017-03381',
      primarySummary: 'Large Animal Nutrition & Mastitis',
      secondarySummary: 'Awadh Pashu Chikitsa Kendra',
      location: 'Lucknow, Uttar Pradesh',
      email: 'rameshwar.tiwari.demo@example.com',
      phone: '+91 94150 61204',
      submittedDate: '08 Apr 2026',
      status: 'Rejected',
      veterinarianProfile: {
        gender: 'Male',
        experience: '8 years',
        languagesSpoken: 'Hindi, English',
        qualification: 'B.V.Sc & A.H.',
        university: 'UP Pandit Deen Dayal Upadhyaya Pashu Chikitsa Vigyan Vishwavidyalaya (DUVASU)',
        graduationYear: '2017',
        specialization: 'Large Animal Nutrition & Mastitis',
        councilName: 'Uttar Pradesh Veterinary Council (UPSVC)',
        councilRegistrationNumber: 'UPSVC-2017-03381',
        registrationValidUntil: 'Expired (31 Mar 2023 â€” Renewal Needed)',
        certificateTitle: 'Uttar Pradesh Veterinary Council Renewal Certificate',
        certificateFileName: 'upsvc_expired_2023.pdf',
        certificateIssuedDate: '11 May 2017',
        certificateIssuingAuthority: 'Uttar Pradesh Veterinary Council, Lucknow',
        certificateStatus: 'Needs Re-upload',
        clinicName: 'Awadh Pashu Chikitsa Kendra',
        clinicType: 'Rural Livestock Consultation Clinic',
        clinicAddress: 'Sector 8, Sitapur Road, Jankipuram Extension',
        city: 'Lucknow',
        state: 'Uttar Pradesh',
        pinCode: '226021',
        consultationHours: 'Monâ€“Sat, 09:00 AM â€“ 05:30 PM',
        emergencyAvailability: 'Daytime farm visits only',
      },
      documents: [
        {
          id: 'DOC-V205-1',
          title: 'Expired Council Renewal Receipt',
          referenceCode: 'UPSVC-2017-03381',
          fileName: 'upsvc_expired_2023.pdf',
          submittedDate: '08 Apr 2026',
          status: 'Needs Re-upload',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-VET-205', mono: true },
        { label: 'Council Registration No.', value: 'UPSVC-2017-03381', mono: true },
        { label: 'Qualification', value: 'B.V.Sc & A.H.' },
        { label: 'Specialization', value: 'Large Animal Nutrition & Mastitis' },
        { label: 'Clinic / Practice', value: 'Awadh Pashu Chikitsa Kendra' },
        { label: 'Experience', value: '8 years' },
        { label: 'Phone', value: '+91 94150 61204', mono: true },
        { label: 'Email', value: 'rameshwar.tiwari.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-V205-1',
          timestamp: '08 Apr 2026, 12:15 PM',
          actor: 'Veterinarian Onboarding Portal',
          status: 'Pending',
          note: 'Submitted council registration scan.',
        },
        {
          id: 'HIS-V205-2',
          timestamp: '09 Apr 2026, 04:40 PM',
          actor: 'Credential Compliance Officer',
          status: 'Rejected',
          note: 'Council renewal certificate was expired; requested current valid renewal copy.',
        },
      ],
    },
    {
      id: 'VRF-VET-206',
      category: 'veterinarians',
      applicantName: 'Dr. Meenakshi Sundaram',
      referenceNumber: 'TNSVC-2015-01944',
      primarySummary: 'Vaccination & Preventive Epidemiology',
      secondarySummary: 'Kongu Veterinary Polyclinic',
      location: 'Coimbatore, Tamil Nadu',
      email: 'meenakshi.s.demo@example.com',
      phone: '+91 94420 55812',
      submittedDate: '04 Apr 2026',
      status: 'Verified',
      veterinarianProfile: {
        gender: 'Female',
        experience: '10 years',
        languagesSpoken: 'Tamil, English, Malayalam',
        qualification: 'B.V.Sc & A.H., M.V.Sc (Epidemiology)',
        university: 'Tamil Nadu Veterinary and Animal Sciences University (TANUVAS)',
        graduationYear: '2015',
        specialization: 'Vaccination & Preventive Epidemiology',
        councilName: 'Tamil Nadu State Veterinary Council (TNSVC)',
        councilRegistrationNumber: 'TNSVC-2015-01944',
        registrationValidUntil: '31 Dec 2030',
        certificateTitle: 'TNSVC Active Registration Certificate',
        certificateFileName: 'tnsvc_reg_cert.pdf',
        certificateIssuedDate: '27 Aug 2015',
        certificateIssuingAuthority: 'Tamil Nadu State Veterinary Council, Chennai',
        certificateStatus: 'Checked',
        clinicName: 'Kongu Veterinary Polyclinic',
        clinicType: 'Preventive Care & Diagnostic Polyclinic',
        clinicAddress: '112 Avinashi Road, Peelamedu Agri Complex',
        city: 'Coimbatore',
        state: 'Tamil Nadu',
        pinCode: '641004',
        consultationHours: 'Monâ€“Sat, 09:00 AM â€“ 06:30 PM',
        emergencyAvailability: 'Scheduled herd vaccination & urgent triage',
      },
      documents: [
        {
          id: 'DOC-V206-1',
          title: 'TNSVC Registration Certificate',
          referenceCode: 'TNSVC-2015-01944',
          fileName: 'tnsvc_reg_cert.pdf',
          submittedDate: '04 Apr 2026',
          status: 'Checked',
        },
        {
          id: 'DOC-V206-2',
          title: 'TANUVAS Degree Certificate',
          referenceCode: 'TANUVAS-2015-088',
          fileName: 'tanuvas_degree.pdf',
          submittedDate: '04 Apr 2026',
          status: 'Checked',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-VET-206', mono: true },
        { label: 'Council Registration No.', value: 'TNSVC-2015-01944', mono: true },
        { label: 'Qualification', value: 'B.V.Sc & A.H., M.V.Sc (Epidemiology)' },
        { label: 'Specialization', value: 'Vaccination & Preventive Epidemiology' },
        { label: 'Clinic / Practice', value: 'Kongu Veterinary Polyclinic' },
        { label: 'Experience', value: '10 years' },
        { label: 'Phone', value: '+91 94420 55812', mono: true },
        { label: 'Email', value: 'meenakshi.s.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-V206-1',
          timestamp: '04 Apr 2026, 10:00 AM',
          actor: 'Veterinarian Onboarding Portal',
          status: 'Pending',
          note: 'Credentials submitted.',
        },
        {
          id: 'HIS-V206-2',
          timestamp: '05 Apr 2026, 03:30 PM',
          actor: 'Platform Admin',
          status: 'Verified',
          note: 'TNSVC certificate and TANUVAS degree verified.',
        },
      ],
    },
    {
      id: 'VRF-VET-207',
      category: 'veterinarians',
      applicantName: 'Dr. Gurpreet Singh Gill',
      referenceNumber: 'PSVC-2018-04921',
      primarySummary: 'Dairy Buffalo Reproduction & Obstetrics',
      secondarySummary: 'Malwa Livestock Care Clinic',
      location: 'Amritsar, Punjab',
      email: 'gurpreet.gill.demo@example.com',
      phone: '+91 98150 49210',
      submittedDate: '17 Apr 2026',
      status: 'Pending',
      veterinarianProfile: {
        gender: 'Male',
        experience: '7 years',
        languagesSpoken: 'Punjabi, Hindi, English',
        qualification: 'B.V.Sc & A.H., M.V.Sc (Gynaecology)',
        university: 'Guru Angad Dev Veterinary and Animal Sciences University (GADVASU)',
        graduationYear: '2018',
        specialization: 'Dairy Buffalo Reproduction & Obstetrics',
        councilName: 'Punjab State Veterinary Council (PSVC)',
        councilRegistrationNumber: 'PSVC-2018-04921',
        registrationValidUntil: '31 Mar 2028',
        certificateTitle: 'Punjab State Veterinary Council License',
        certificateFileName: 'psvc_license_scan.pdf',
        certificateIssuedDate: '10 Jul 2018',
        certificateIssuingAuthority: 'Punjab State Veterinary Council, SAS Nagar',
        certificateStatus: 'Submitted',
        clinicName: 'Malwa Livestock Care Clinic',
        clinicType: 'Dairy Reproduction & Field Clinic',
        clinicAddress: 'GT Road, Near Verka Milk Plant, Batala Bypass',
        city: 'Amritsar',
        state: 'Punjab',
        pinCode: '143001',
        consultationHours: 'Monâ€“Sat, 08:30 AM â€“ 06:30 PM',
        emergencyAvailability: 'On-call calving & obstetric emergencies',
      },
      documents: [
        {
          id: 'DOC-V207-1',
          title: 'Punjab State Vet Council License',
          referenceCode: 'PSVC-2018-04921',
          fileName: 'psvc_license_scan.pdf',
          submittedDate: '17 Apr 2026',
          status: 'Submitted',
        },
        {
          id: 'DOC-V207-2',
          title: 'GADVASU Degree Certificate',
          referenceCode: 'GADVASU-2018-219',
          fileName: 'gadvasu_bvsc_cert.pdf',
          submittedDate: '17 Apr 2026',
          status: 'Submitted',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-VET-207', mono: true },
        { label: 'Council Registration No.', value: 'PSVC-2018-04921', mono: true },
        { label: 'Qualification', value: 'B.V.Sc & A.H., M.V.Sc (Gynaecology)' },
        { label: 'Specialization', value: 'Dairy Buffalo Reproduction & Obstetrics' },
        { label: 'Clinic / Practice', value: 'Malwa Livestock Care Clinic' },
        { label: 'Experience', value: '7 years' },
        { label: 'Phone', value: '+91 98150 49210', mono: true },
        { label: 'Email', value: 'gurpreet.gill.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-V207-1',
          timestamp: '17 Apr 2026, 04:20 PM',
          actor: 'Veterinarian Onboarding Portal',
          status: 'Pending',
          note: 'Submitted PSVC license and GADVASU degree for verification.',
        },
      ],
    },
    {
      id: 'VRF-VET-208',
      category: 'veterinarians',
      applicantName: 'Dr. Shashank Gowda',
      referenceNumber: 'KSVC-2017-03182',
      primarySummary: 'Ruminant Medicine & Field Diagnostics',
      secondarySummary: 'Cauvery Animal Wellness Centre',
      location: 'Mysuru, Karnataka',
      email: 'shashank.gowda.demo@example.com',
      phone: '+91 98451 31820',
      submittedDate: '11 Apr 2026',
      status: 'Verified',
      veterinarianProfile: {
        gender: 'Male',
        experience: '8 years',
        languagesSpoken: 'Kannada, English, Hindi',
        qualification: 'B.V.Sc & A.H.',
        university: 'Karnataka Veterinary, Animal and Fisheries Sciences University (KVAFSU)',
        graduationYear: '2017',
        specialization: 'Ruminant Medicine & Field Diagnostics',
        councilName: 'Karnataka Veterinary Council (KSVC)',
        councilRegistrationNumber: 'KSVC-2017-03182',
        registrationValidUntil: '31 Mar 2029',
        certificateTitle: 'Karnataka Veterinary Council Registration Certificate',
        certificateFileName: 'ksvc_registration.pdf',
        certificateIssuedDate: '03 Aug 2017',
        certificateIssuingAuthority: 'Karnataka Veterinary Council, Bengaluru',
        certificateStatus: 'Checked',
        clinicName: 'Cauvery Animal Wellness Centre',
        clinicType: 'Field Diagnostics & Livestock Clinic',
        clinicAddress: 'No. 42, Hunsur Main Road, Bogadi 2nd Stage',
        city: 'Mysuru',
        state: 'Karnataka',
        pinCode: '570026',
        consultationHours: 'Monâ€“Sat, 09:00 AM â€“ 06:00 PM',
        emergencyAvailability: 'On-call rural emergency support',
      },
      documents: [
        {
          id: 'DOC-V208-1',
          title: 'Karnataka State Vet Council ID',
          referenceCode: 'KSVC-2017-03182',
          fileName: 'ksvc_registration.pdf',
          submittedDate: '11 Apr 2026',
          status: 'Checked',
        },
        {
          id: 'DOC-V208-2',
          title: 'KVAFSU Degree Certificate',
          referenceCode: 'KVAFSU-2017-145',
          fileName: 'kvafsu_degree.pdf',
          submittedDate: '11 Apr 2026',
          status: 'Checked',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-VET-208', mono: true },
        { label: 'Council Registration No.', value: 'KSVC-2017-03182', mono: true },
        { label: 'Qualification', value: 'B.V.Sc & A.H.' },
        { label: 'Specialization', value: 'Ruminant Medicine & Field Diagnostics' },
        { label: 'Clinic / Practice', value: 'Cauvery Animal Wellness Centre' },
        { label: 'Experience', value: '8 years' },
        { label: 'Phone', value: '+91 98451 31820', mono: true },
        { label: 'Email', value: 'shashank.gowda.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-V208-1',
          timestamp: '11 Apr 2026, 11:10 AM',
          actor: 'Veterinarian Onboarding Portal',
          status: 'Pending',
          note: 'Practitioner submission received.',
        },
        {
          id: 'HIS-V208-2',
          timestamp: '12 Apr 2026, 02:45 PM',
          actor: 'Platform Admin',
          status: 'Verified',
          note: 'Verified active KSVC registration.',
        },
      ],
    },

    // =========================================================================
    // GOSHALAS (8 Sample Records)
    // =========================================================================
    {
      id: 'VRF-GSH-301',
      category: 'goshalas',
      applicantName: 'Narmada Gau Seva Samiti',
      referenceNumber: 'AWBI-MP-2021-0519',
      primarySummary: 'Trustee: Raghavendra Sharma',
      secondarySummary: '210 / 260 Cattle Capacity',
      location: 'Indore, Madhya Pradesh',
      email: 'narmada.gausamiti.demo@example.com',
      phone: '+91 98260 31005',
      submittedDate: '17 Apr 2026',
      status: 'Pending',
      goshalaProfile: {
        establishedYear: '2016',
        organizationType: 'Public Charitable Trust',
        shelterAddress: 'Plot 14, Rau-Pithampur Link Road, Near Bypass',
        city: 'Indore',
        state: 'Madhya Pradesh',
        pinCode: '453331',
        trusteeName: 'Raghavendra Sharma',
        trusteeRole: 'Managing Trustee',
        trusteePhone: '+91 98260 31005',
        trusteeIdProof: 'ID-XXXX-6120',
        totalTrustees: '7 Trustees',
        trustRegistrationNumber: 'MP-TRUST-88412',
        trustRegistrationAuthority: 'Registrar of Public Trusts, Indore',
        trustRegistrationDate: '14 Sep 2016',
        awbiApplicable: true,
        awbiRegistrationNumber: 'AWBI-MP-2021-0519',
        awbiStatus: 'Active AWBI Recognition (Valid till Mar 2028)',
        stateWelfareBoard: 'MP Gopalan & Pashudhan Samvardhan Board',
        landOwnershipType: 'Owned Trust Land (Khasra / Registry Deed)',
        totalLandArea: '6.8 Acres',
        landDocumentTitle: 'Registered Trust Land Sale Deed & Khasra Copy',
        landDocumentRef: 'LAND-MP-IND-4019',
        landDocumentFileName: 'narmada_land_deed.pdf',
        landDocumentDate: '17 Apr 2026',
        landDocumentStatus: 'Submitted',
        currentCattleCount: 210,
        maxCapacity: 260,
        coveredShedCount: 5,
        quarantineBayCapacity: 18,
        waterAndFodderStorage: '2 Borewells, overhead tank & 40-ton dry fodder godown',
        veterinarySupport: 'Visiting district veterinarian twice weekly + first-aid room',
        ambulanceAvailable: 'Yes â€” 1 cattle rescue & transport van',
      },
      documents: [
        {
          id: 'DOC-G301-1',
          title: 'AWBI / State Goshala Registration',
          referenceCode: 'AWBI-MP-2021-0519',
          fileName: 'awbi_mp_certificate.pdf',
          submittedDate: '17 Apr 2026',
          status: 'Submitted',
        },
        {
          id: 'DOC-G301-2',
          title: 'Public Charitable Trust Deed',
          referenceCode: 'MP-TRUST-88412',
          fileName: 'narmada_trust_deed.pdf',
          submittedDate: '17 Apr 2026',
          status: 'Submitted',
        },
        {
          id: 'DOC-G301-3',
          title: 'Shelter Facility & Quarantine Checklist',
          referenceCode: 'INSP-MP-2026-14',
          fileName: 'shelter_inspection_checklist.pdf',
          submittedDate: '17 Apr 2026',
          status: 'Submitted',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-GSH-301', mono: true },
        { label: 'Welfare Board Reg. No.', value: 'AWBI-MP-2021-0519', mono: true },
        { label: 'Contact Person / Trustee', value: 'Raghavendra Sharma' },
        { label: 'Current Cattle / Capacity', value: '210 / 260 Animals' },
        { label: 'Shelter Address', value: 'Plot 14, Rau-Pithampur Link Road, Indore' },
        { label: 'City & State', value: 'Indore, Madhya Pradesh' },
        { label: 'Phone', value: '+91 98260 31005', mono: true },
        { label: 'Email', value: 'narmada.gausamiti.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-G301-1',
          timestamp: '17 Apr 2026, 09:55 AM',
          actor: 'Goshala Onboarding Portal',
          status: 'Pending',
          note: 'Submitted AWBI certificate, trust deed, and capacity inspection report.',
        },
      ],
    },
    {
      id: 'VRF-GSH-302',
      category: 'goshalas',
      applicantName: 'Braj Gauraksha Kendra',
      referenceNumber: 'AWBI-UP-2019-0334',
      primarySummary: 'Trustee: Govind Prasad Mishra',
      secondarySummary: '485 / 550 Cattle Capacity',
      location: 'Vrindavan, Uttar Pradesh',
      email: 'braj.gauraksha.demo@example.com',
      phone: '+91 98371 31004',
      submittedDate: '16 Apr 2026',
      status: 'Under Review',
      goshalaProfile: {
        establishedYear: '2012',
        organizationType: 'Registered Gau Seva Society',
        shelterAddress: 'Parikrama Marg, Sunrakh Bangar',
        city: 'Vrindavan',
        state: 'Uttar Pradesh',
        pinCode: '281121',
        trusteeName: 'Govind Prasad Mishra',
        trusteeRole: 'Secretary & Chief Caretaker',
        trusteePhone: '+91 98371 31004',
        trusteeIdProof: 'ID-XXXX-3814',
        totalTrustees: '9 Governing Members',
        trustRegistrationNumber: 'UP-SOC-2012-4920',
        trustRegistrationAuthority: 'Registrar of Firms, Societies & Chits, Agra',
        trustRegistrationDate: '22 Nov 2012',
        awbiApplicable: true,
        awbiRegistrationNumber: 'AWBI-UP-2019-0334',
        awbiStatus: 'Active AWBI Recognition',
        stateWelfareBoard: 'Uttar Pradesh Gau Seva Aayog',
        landOwnershipType: '30-Year Registered Charitable Lease',
        totalLandArea: '11.4 Acres',
        landDocumentTitle: 'Registered 30-Year Land Lease Agreement & Khatauni',
        landDocumentRef: 'LAND-UP-MTR-2188',
        landDocumentFileName: 'braj_lease_khatauni.pdf',
        landDocumentDate: '16 Apr 2026',
        landDocumentStatus: 'Checked',
        currentCattleCount: 485,
        maxCapacity: 550,
        coveredShedCount: 9,
        quarantineBayCapacity: 35,
        waterAndFodderStorage: '3 Submersible wells, green fodder plots & 90-ton silo',
        veterinarySupport: 'Full-time resident paravet + on-call veterinary surgeon',
        ambulanceAvailable: 'Yes â€” 2 hydraulic cattle rescue vans',
      },
      documents: [
        {
          id: 'DOC-G302-1',
          title: 'State Gau Seva Aayog Certificate',
          referenceCode: 'AWBI-UP-2019-0334',
          fileName: 'up_gauseva_reg.pdf',
          submittedDate: '16 Apr 2026',
          status: 'Checked',
        },
        {
          id: 'DOC-G302-2',
          title: 'Veterinary Tie-Up Confirmation Letter',
          referenceCode: 'VET-MOU-UP-2026',
          fileName: 'vet_visiting_mou.pdf',
          submittedDate: '16 Apr 2026',
          status: 'Submitted',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-GSH-302', mono: true },
        { label: 'Welfare Board Reg. No.', value: 'AWBI-UP-2019-0334', mono: true },
        { label: 'Contact Person / Trustee', value: 'Govind Prasad Mishra' },
        { label: 'Current Cattle / Capacity', value: '485 / 550 Animals' },
        { label: 'Shelter Address', value: 'Parikrama Marg, Sunrakh Bangar, Vrindavan' },
        { label: 'City & State', value: 'Vrindavan, Uttar Pradesh' },
        { label: 'Phone', value: '+91 98371 31004', mono: true },
        { label: 'Email', value: 'braj.gauraksha.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-G302-1',
          timestamp: '16 Apr 2026, 10:30 AM',
          actor: 'Goshala Onboarding Portal',
          status: 'Pending',
          note: 'Initial registration documents uploaded.',
        },
        {
          id: 'HIS-G302-2',
          timestamp: '17 Apr 2026, 01:15 PM',
          actor: 'Shelter Verification Lead',
          status: 'Under Review',
          note: 'Welfare board ID verified; reviewing on-call veterinarian tie-up letter.',
        },
      ],
    },
    {
      id: 'VRF-GSH-303',
      category: 'goshalas',
      applicantName: 'Shree Kamdhenu Gau Seva Ashram',
      referenceNumber: 'AWBI-MH-2018-0412',
      primarySummary: 'Trustee: Madhavrao Deshpande',
      secondarySummary: '340 / 400 Cattle Capacity',
      location: 'Pune, Maharashtra',
      email: 'kamdhenu.ashram.demo@example.com',
      phone: '+91 98220 31001',
      submittedDate: '10 Jan 2026',
      status: 'Verified',
      goshalaProfile: {
        establishedYear: '2010',
        organizationType: 'Public Charitable Trust (Section 12A)',
        shelterAddress: 'Survey No. 48, Mulshi Road, Near Kasarsai Dam',
        city: 'Pune',
        state: 'Maharashtra',
        pinCode: '411057',
        trusteeName: 'Madhavrao Deshpande',
        trusteeRole: 'Chairman & Managing Trustee',
        trusteePhone: '+91 98220 31001',
        trusteeIdProof: 'ID-XXXX-7741',
        totalTrustees: '11 Board Trustees',
        trustRegistrationNumber: 'MH-CC-2018-4412',
        trustRegistrationAuthority: 'Office of the Charity Commissioner, Pune',
        trustRegistrationDate: '04 Mar 2010',
        awbiApplicable: true,
        awbiRegistrationNumber: 'AWBI-MH-2018-0412',
        awbiStatus: 'Active AWBI Recognition (Verified)',
        stateWelfareBoard: 'Maharashtra Goseva Ayog',
        landOwnershipType: 'Owned Trust Agricultural Land (7/12 Extract)',
        totalLandArea: '14.0 Acres',
        landDocumentTitle: '7/12 Satbara Extract & Trust Property Card',
        landDocumentRef: 'LAND-MH-PUN-7740',
        landDocumentFileName: 'kamdhenu_712_extract.pdf',
        landDocumentDate: '10 Jan 2026',
        landDocumentStatus: 'Checked',
        currentCattleCount: 340,
        maxCapacity: 400,
        coveredShedCount: 8,
        quarantineBayCapacity: 30,
        waterAndFodderStorage: 'Dam pipeline + 2 borewells & 75-ton fodder store',
        veterinarySupport: 'Dedicated in-house veterinary doctor & dispensary',
        ambulanceAvailable: 'Yes â€” 2 rescue vans with winch',
      },
      documents: [
        {
          id: 'DOC-G303-1',
          title: 'AWBI Registration Certificate',
          referenceCode: 'AWBI-MH-2018-0412',
          fileName: 'kamdhenu_awbi_cert.pdf',
          submittedDate: '10 Jan 2026',
          status: 'Checked',
        },
        {
          id: 'DOC-G303-2',
          title: 'Charity Commissioner Trust Certificate',
          referenceCode: 'MH-CC-2018-4412',
          fileName: 'charity_commissioner_cert.pdf',
          submittedDate: '10 Jan 2026',
          status: 'Checked',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-GSH-303', mono: true },
        { label: 'Welfare Board Reg. No.', value: 'AWBI-MH-2018-0412', mono: true },
        { label: 'Contact Person / Trustee', value: 'Madhavrao Deshpande' },
        { label: 'Current Cattle / Capacity', value: '340 / 400 Animals' },
        { label: 'Shelter Address', value: 'Survey No. 48, Mulshi Road, Near Kasarsai Dam' },
        { label: 'City & State', value: 'Pune, Maharashtra' },
        { label: 'Phone', value: '+91 98220 31001', mono: true },
        { label: 'Email', value: 'kamdhenu.ashram.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-G303-1',
          timestamp: '10 Jan 2026, 11:00 AM',
          actor: 'Goshala Onboarding Portal',
          status: 'Pending',
          note: 'Submitted sanctuary registration documents.',
        },
        {
          id: 'HIS-G303-2',
          timestamp: '11 Jan 2026, 04:00 PM',
          actor: 'Platform Admin',
          status: 'Verified',
          note: 'AWBI registration and charity trust certificate verified.',
        },
      ],
    },
    {
      id: 'VRF-GSH-304',
      category: 'goshalas',
      applicantName: 'Bansi Gir Gau Shelter Trust',
      referenceNumber: 'AWBI-GJ-2020-0276',
      primarySummary: 'Trustee: Natwarlal Parmar',
      secondarySummary: '295 / 350 Cattle Capacity',
      location: 'Ahmedabad, Gujarat',
      email: 'bansigir.shelter.demo@example.com',
      phone: '+91 98251 31003',
      submittedDate: '18 Apr 2026',
      status: 'Pending',
      goshalaProfile: {
        establishedYear: '2018',
        organizationType: 'Charitable Gau Shelter Trust',
        shelterAddress: 'Sanand-Bavla Highway, Village Iyava',
        city: 'Ahmedabad',
        state: 'Gujarat',
        pinCode: '382170',
        trusteeName: 'Natwarlal Parmar',
        trusteeRole: 'Managing Trustee',
        trusteePhone: '+91 98251 31003',
        trusteeIdProof: 'ID-XXXX-2950',
        totalTrustees: '6 Trustees',
        trustRegistrationNumber: 'GJ-TR-2018-6192',
        trustRegistrationAuthority: 'Charity Commissioner, Ahmedabad Region',
        trustRegistrationDate: '19 Feb 2018',
        awbiApplicable: false,
        awbiStatus: 'Not Applicable â€” Registered under Gujarat Gauseva & Gauchar Vikas Board',
        stateWelfareBoard: 'Gujarat Gauseva & Gauchar Vikas Board',
        landOwnershipType: 'Owned Trust Land (7/12 & 8A Extract)',
        totalLandArea: '9.2 Acres',
        landDocumentTitle: 'Gujarat 7/12 & 8A Land Ownership Record',
        landDocumentRef: 'LAND-GJ-AMD-3092',
        landDocumentFileName: 'bansigir_712_8a.pdf',
        landDocumentDate: '18 Apr 2026',
        landDocumentStatus: 'Submitted',
        currentCattleCount: 295,
        maxCapacity: 350,
        coveredShedCount: 6,
        quarantineBayCapacity: 24,
        waterAndFodderStorage: 'Solar borewell, drinking troughs & 55-ton fodder shed',
        veterinarySupport: 'Tie-up with Sanand Taluka Veterinary Polyclinic',
        ambulanceAvailable: 'Yes â€” 1 shared regional cattle ambulance',
      },
      documents: [
        {
          id: 'DOC-G304-1',
          title: 'Gujarat Gau Seva Board Reg.',
          referenceCode: 'AWBI-GJ-2020-0276',
          fileName: 'gj_gauseva_reg.pdf',
          submittedDate: '18 Apr 2026',
          status: 'Submitted',
        },
        {
          id: 'DOC-G304-2',
          title: 'Trustee Authorization Letter',
          referenceCode: 'GJ-TR-2026-091',
          fileName: 'trustee_auth_letter.pdf',
          submittedDate: '18 Apr 2026',
          status: 'Submitted',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-GSH-304', mono: true },
        { label: 'Welfare Board Reg. No.', value: 'AWBI-GJ-2020-0276', mono: true },
        { label: 'Contact Person / Trustee', value: 'Natwarlal Parmar' },
        { label: 'Current Cattle / Capacity', value: '295 / 350 Animals' },
        { label: 'Shelter Address', value: 'Sanand-Bavla Highway, Village Iyava' },
        { label: 'City & State', value: 'Ahmedabad, Gujarat' },
        { label: 'Phone', value: '+91 98251 31003', mono: true },
        { label: 'Email', value: 'bansigir.shelter.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-G304-1',
          timestamp: '18 Apr 2026, 09:10 AM',
          actor: 'Goshala Onboarding Portal',
          status: 'Pending',
          note: 'Verification request created and queued for document check.',
        },
      ],
    },
    {
      id: 'VRF-GSH-305',
      category: 'goshalas',
      applicantName: 'Vindhya Gau Ashray Kendra',
      referenceNumber: 'AWBI-MP-2022-0740',
      primarySummary: 'Trustee: Devendra Pratap Singh',
      secondarySummary: '125 / 150 Cattle Capacity',
      location: 'Rewa, Madhya Pradesh',
      email: 'vindhya.gauashray.demo@example.com',
      phone: '+91 94251 31013',
      submittedDate: '07 Apr 2026',
      status: 'Rejected',
      goshalaProfile: {
        establishedYear: '2022',
        organizationType: 'Community Gau Ashray Society',
        shelterAddress: 'Chorhata Bypass Road, Near Industrial Area',
        city: 'Rewa',
        state: 'Madhya Pradesh',
        pinCode: '486006',
        trusteeName: 'Devendra Pratap Singh',
        trusteeRole: 'President',
        trusteePhone: '+91 94251 31013',
        trusteeIdProof: 'ID-XXXX-8402',
        totalTrustees: '5 Committee Members',
        trustRegistrationNumber: 'MP-SOC-2022-9104',
        trustRegistrationAuthority: 'Assistant Registrar of Societies, Rewa (Unsigned Copy)',
        trustRegistrationDate: '08 May 2022',
        awbiApplicable: false,
        awbiStatus: 'Not Applicable â€” Pending State Board Renewal',
        stateWelfareBoard: 'MP Gopalan & Pashudhan Samvardhan Board',
        landOwnershipType: 'Gram Panchayat Allotment (Renewal Pending)',
        totalLandArea: '3.0 Acres',
        landDocumentTitle: 'Panchayat Land Allotment Resolution (Incomplete)',
        landDocumentRef: 'LAND-MP-RWA-1102',
        landDocumentFileName: 'rewa_panchayat_letter.pdf',
        landDocumentDate: '07 Apr 2026',
        landDocumentStatus: 'Needs Re-upload',
        currentCattleCount: 125,
        maxCapacity: 150,
        coveredShedCount: 3,
        quarantineBayCapacity: 8,
        waterAndFodderStorage: '1 Borewell & 15-ton covered fodder room',
        veterinarySupport: 'On-call block veterinary officer',
        ambulanceAvailable: 'No â€” relies on district mobile veterinary unit',
      },
      documents: [
        {
          id: 'DOC-G305-1',
          title: 'Unsigned Society Registration Copy',
          referenceCode: 'AWBI-MP-2022-0740',
          fileName: 'unsigned_society_copy.pdf',
          submittedDate: '07 Apr 2026',
          status: 'Needs Re-upload',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-GSH-305', mono: true },
        { label: 'Welfare Board Reg. No.', value: 'AWBI-MP-2022-0740', mono: true },
        { label: 'Contact Person / Trustee', value: 'Devendra Pratap Singh' },
        { label: 'Current Cattle / Capacity', value: '125 / 150 Animals' },
        { label: 'Shelter Address', value: 'Chorhata Bypass Road, Rewa' },
        { label: 'City & State', value: 'Rewa, Madhya Pradesh' },
        { label: 'Phone', value: '+91 94251 31013', mono: true },
        { label: 'Email', value: 'vindhya.gauashray.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-G305-1',
          timestamp: '07 Apr 2026, 01:05 PM',
          actor: 'Goshala Onboarding Portal',
          status: 'Pending',
          note: 'Uploaded shelter application.',
        },
        {
          id: 'HIS-G305-2',
          timestamp: '08 Apr 2026, 05:30 PM',
          actor: 'Shelter Verification Lead',
          status: 'Rejected',
          note: 'Society registration copy was unsigned and missing registrar stamp.',
        },
      ],
    },
    {
      id: 'VRF-GSH-306',
      category: 'goshalas',
      applicantName: 'Gopalkrishna Gaushala Sansthan',
      referenceNumber: 'AWBI-RJ-2016-0198',
      primarySummary: 'Trustee: Bhanwarlal Shekhawat',
      secondarySummary: '620 / 750 Cattle Capacity',
      location: 'Jaipur, Rajasthan',
      email: 'gopalkrishna.sansthan.demo@example.com',
      phone: '+91 98291 31002',
      submittedDate: '15 Jan 2026',
      status: 'Verified',
      goshalaProfile: {
        establishedYear: '2008',
        organizationType: 'Public Charitable Sansthan',
        shelterAddress: 'NH-52 Bypass, Gram Rampura, Sikar Road',
        city: 'Jaipur',
        state: 'Rajasthan',
        pinCode: '302013',
        trusteeName: 'Bhanwarlal Shekhawat',
        trusteeRole: 'Chief Trustee',
        trusteePhone: '+91 98291 31002',
        trusteeIdProof: 'ID-XXXX-5209',
        totalTrustees: '12 Board Trustees',
        trustRegistrationNumber: 'RJ-DEV-2008-1904',
        trustRegistrationAuthority: 'Devasthan Department, Government of Rajasthan',
        trustRegistrationDate: '16 Apr 2008',
        awbiApplicable: true,
        awbiRegistrationNumber: 'AWBI-RJ-2016-0198',
        awbiStatus: 'Active AWBI Recognition (Verified)',
        stateWelfareBoard: 'Directorate of Gopalan, Rajasthan',
        landOwnershipType: 'Owned Sansthan Land & Registered Lease Annex',
        totalLandArea: '18.5 Acres',
        landDocumentTitle: 'Jamabandi Land Record & Approved Shed Blueprint',
        landDocumentRef: 'RJ-LAND-2016-88',
        landDocumentFileName: 'shed_layout_approved.pdf',
        landDocumentDate: '15 Jan 2026',
        landDocumentStatus: 'Checked',
        currentCattleCount: 620,
        maxCapacity: 750,
        coveredShedCount: 12,
        quarantineBayCapacity: 45,
        waterAndFodderStorage: '4 Borewells, solar water pumps & 120-ton fodder barn',
        veterinarySupport: '2 Full-time veterinarians & on-site surgical ward',
        ambulanceAvailable: 'Yes â€” 3 dedicated cattle rescue vans',
      },
      documents: [
        {
          id: 'DOC-G306-1',
          title: 'Rajasthan Gopalan Dept. Certificate',
          referenceCode: 'AWBI-RJ-2016-0198',
          fileName: 'rj_gopalan_cert.pdf',
          submittedDate: '15 Jan 2026',
          status: 'Checked',
        },
        {
          id: 'DOC-G306-2',
          title: 'Land Lease & Shed Blueprint',
          referenceCode: 'RJ-LAND-2016-88',
          fileName: 'shed_layout_approved.pdf',
          submittedDate: '15 Jan 2026',
          status: 'Checked',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-GSH-306', mono: true },
        { label: 'Welfare Board Reg. No.', value: 'AWBI-RJ-2016-0198', mono: true },
        { label: 'Contact Person / Trustee', value: 'Bhanwarlal Shekhawat' },
        { label: 'Current Cattle / Capacity', value: '620 / 750 Animals' },
        { label: 'Shelter Address', value: 'NH-52 Bypass, Gram Rampura, Sikar Road' },
        { label: 'City & State', value: 'Jaipur, Rajasthan' },
        { label: 'Phone', value: '+91 98291 31002', mono: true },
        { label: 'Email', value: 'gopalkrishna.sansthan.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-G306-1',
          timestamp: '15 Jan 2026, 09:00 AM',
          actor: 'Goshala Onboarding Portal',
          status: 'Pending',
          note: 'Documents submitted.',
        },
        {
          id: 'HIS-G306-2',
          timestamp: '16 Jan 2026, 03:20 PM',
          actor: 'Platform Admin',
          status: 'Verified',
          note: 'State Gopalan department certificate and shelter layout approved.',
        },
      ],
    },
    {
      id: 'VRF-GSH-307',
      category: 'goshalas',
      applicantName: 'Maruthamalai Pasumadam Trust',
      referenceNumber: 'AWBI-TN-2021-0614',
      primarySummary: 'Trustee: Subramanian Iyer',
      secondarySummary: '180 / 220 Cattle Capacity',
      location: 'Coimbatore, Tamil Nadu',
      email: 'maruthamalai.pasumadam.demo@example.com',
      phone: '+91 94431 31008',
      submittedDate: '17 Apr 2026',
      status: 'Pending',
      goshalaProfile: {
        establishedYear: '2017',
        organizationType: 'Registered Charitable Trust',
        shelterAddress: 'Vadavalli Foothills Road, Maruthamalai',
        city: 'Coimbatore',
        state: 'Tamil Nadu',
        pinCode: '641046',
        trusteeName: 'Subramanian Iyer',
        trusteeRole: 'Founder & Managing Trustee',
        trusteePhone: '+91 94431 31008',
        trusteeIdProof: 'ID-XXXX-4418',
        totalTrustees: '7 Trustees',
        trustRegistrationNumber: 'TN-TR-2017-3328',
        trustRegistrationAuthority: 'Sub-Registrar Office, Coimbatore North',
        trustRegistrationDate: '29 Jun 2017',
        awbiApplicable: true,
        awbiRegistrationNumber: 'AWBI-TN-2021-0614',
        awbiStatus: 'Active AWBI Recognition',
        stateWelfareBoard: 'Tamil Nadu Animal Welfare Board',
        landOwnershipType: 'Owned Trust Patta Land',
        totalLandArea: '5.6 Acres',
        landDocumentTitle: 'Tamil Nadu Patta, Chitta & Trust Sale Deed',
        landDocumentRef: 'LAND-TN-CBE-6140',
        landDocumentFileName: 'maruthamalai_patta_chitta.pdf',
        landDocumentDate: '17 Apr 2026',
        landDocumentStatus: 'Submitted',
        currentCattleCount: 180,
        maxCapacity: 220,
        coveredShedCount: 4,
        quarantineBayCapacity: 15,
        waterAndFodderStorage: 'Open well, rainwater harvesting & 32-ton fodder shed',
        veterinarySupport: 'Weekly visit from TANUVAS alumni veterinary consultant',
        ambulanceAvailable: 'Yes â€” 1 small livestock transport vehicle',
      },
      documents: [
        {
          id: 'DOC-G307-1',
          title: 'AWBI Sanctuary Registration',
          referenceCode: 'AWBI-TN-2021-0614',
          fileName: 'tn_awbi_cert.pdf',
          submittedDate: '17 Apr 2026',
          status: 'Submitted',
        },
        {
          id: 'DOC-G307-2',
          title: 'District Vet Officer Inspection Note',
          referenceCode: 'TN-DVO-2026-44',
          fileName: 'dvo_inspection_note.pdf',
          submittedDate: '17 Apr 2026',
          status: 'Submitted',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-GSH-307', mono: true },
        { label: 'Welfare Board Reg. No.', value: 'AWBI-TN-2021-0614', mono: true },
        { label: 'Contact Person / Trustee', value: 'Subramanian Iyer' },
        { label: 'Current Cattle / Capacity', value: '180 / 220 Animals' },
        { label: 'Shelter Address', value: 'Vadavalli Foothills Road, Coimbatore' },
        { label: 'City & State', value: 'Coimbatore, Tamil Nadu' },
        { label: 'Phone', value: '+91 94431 31008', mono: true },
        { label: 'Email', value: 'maruthamalai.pasumadam.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-G307-1',
          timestamp: '17 Apr 2026, 06:00 PM',
          actor: 'Goshala Onboarding Portal',
          status: 'Pending',
          note: 'Submitted AWBI certificate and DVO inspection note.',
        },
      ],
    },
    {
      id: 'VRF-GSH-308',
      category: 'goshalas',
      applicantName: 'Panchavati Panjrapole Sanstha',
      referenceNumber: 'AWBI-MH-2017-0295',
      primarySummary: 'Trustee: Sharadchandra Joshi',
      secondarySummary: '410 / 480 Cattle Capacity',
      location: 'Nashik, Maharashtra',
      email: 'panchavati.panjrapole.demo@example.com',
      phone: '+91 98225 31009',
      submittedDate: '13 Apr 2026',
      status: 'Verified',
      goshalaProfile: {
        establishedYear: '2005',
        organizationType: 'Public Charitable Panjrapole Trust',
        shelterAddress: 'Dindori Road, Near Mhasrul',
        city: 'Nashik',
        state: 'Maharashtra',
        pinCode: '422004',
        trusteeName: 'Sharadchandra Joshi',
        trusteeRole: 'Managing Trustee',
        trusteePhone: '+91 98225 31009',
        trusteeIdProof: 'ID-XXXX-9103',
        totalTrustees: '9 Board Trustees',
        trustRegistrationNumber: 'MH-NSK-2005-1182',
        trustRegistrationAuthority: 'Charity Commissioner, Nashik Division',
        trustRegistrationDate: '11 Oct 2005',
        awbiApplicable: true,
        awbiRegistrationNumber: 'AWBI-MH-2017-0295',
        awbiStatus: 'Active AWBI Recognition (Verified)',
        stateWelfareBoard: 'Maharashtra Goseva Ayog',
        landOwnershipType: 'Owned Charitable Trust Land (7/12 Extract)',
        totalLandArea: '12.6 Acres',
        landDocumentTitle: '7/12 Land Extract & Annual Welfare Audit Certificate',
        landDocumentRef: 'LAND-MH-NSK-2950',
        landDocumentFileName: 'panchavati_land_audit.pdf',
        landDocumentDate: '13 Apr 2026',
        landDocumentStatus: 'Checked',
        currentCattleCount: 410,
        maxCapacity: 480,
        coveredShedCount: 8,
        quarantineBayCapacity: 28,
        waterAndFodderStorage: '3 Borewells, green napier grass plots & 80-ton storage',
        veterinarySupport: 'Resident veterinarian & isolation recovery ward',
        ambulanceAvailable: 'Yes â€” 2 hydraulic cattle ambulances',
      },
      documents: [
        {
          id: 'DOC-G308-1',
          title: 'AWBI Registration Certificate',
          referenceCode: 'AWBI-MH-2017-0295',
          fileName: 'panchavati_awbi.pdf',
          submittedDate: '13 Apr 2026',
          status: 'Checked',
        },
        {
          id: 'DOC-G308-2',
          title: 'Annual Cattle Welfare Audit',
          referenceCode: 'MH-AUDIT-2026-09',
          fileName: 'welfare_audit_2026.pdf',
          submittedDate: '13 Apr 2026',
          status: 'Checked',
        },
      ],
      details: [
        { label: 'Verification Request ID', value: 'VRF-GSH-308', mono: true },
        { label: 'Welfare Board Reg. No.', value: 'AWBI-MH-2017-0295', mono: true },
        { label: 'Contact Person / Trustee', value: 'Sharadchandra Joshi' },
        { label: 'Current Cattle / Capacity', value: '410 / 480 Animals' },
        { label: 'Shelter Address', value: 'Dindori Road, Near Mhasrul, Nashik' },
        { label: 'City & State', value: 'Nashik, Maharashtra' },
        { label: 'Phone', value: '+91 98225 31009', mono: true },
        { label: 'Email', value: 'panchavati.panjrapole.demo@example.com', mono: true },
      ],
      history: [
        {
          id: 'HIS-G308-1',
          timestamp: '13 Apr 2026, 10:15 AM',
          actor: 'Goshala Onboarding Portal',
          status: 'Pending',
          note: 'Renewal verification submitted.',
        },
        {
          id: 'HIS-G308-2',
          timestamp: '14 Apr 2026, 02:10 PM',
          actor: 'Platform Admin',
          status: 'Verified',
          note: 'Annual welfare audit and registration approved.',
        },
      ],
    },
  ]
