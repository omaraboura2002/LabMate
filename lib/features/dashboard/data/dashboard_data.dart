import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../models/health_metric.dart';
import '../models/lab_test.dart';

const patientStatus = StatusSummary(
  title: 'Patient Status',
  value: 'Stable',
  subtitle: 'Improving compared to last month',
  icon: Icons.favorite,
  color: Colors.green,
);

const healthMetrics = [
  HealthMetric(label: 'Blood Sugar', value: '105 mg/dL'),
  HealthMetric(label: 'Cholesterol', value: '178 mg/dL'),
  HealthMetric(label: 'Blood Pressure', value: '120/80'),
  HealthMetric(label: 'Hemoglobin', value: '13.9 g/dL'),
];

final labTests = [
  LabTest(
    id: 'sample_1',
    testId: 'cbc',
    date: '2026-03-21',
    collectedAt: DateTime(2026, 3, 21),
    name: 'CBC Test',
    status: 'Normal',
    value: null,
    unit: 'panel',
    isCritical: false,
    explanation: 'Sample panel reference.',
    dietAdvice: ['Keep balanced nutrition.'],
    physicalActivityAdvice: ['Stay active at a level that suits your health.'],
    generalLifestyleAdvice: ['Review abnormal blood count components with a clinician.'],
    referenceLow: null,
    referenceHigh: null,
    sampleType: 'Blood',
    source: 'sample_data',
    fastingRequired: false,
    fastingDurationHours: 0,
    preparationInstructions: const [],
    foodRestrictions: const [],
    medicationRestrictions: const [],
    otherRestrictions: const [],
  ),
  LabTest(
    id: 'sample_2',
    testId: 'fasting_blood_glucose',
    date: '2026-03-08',
    collectedAt: DateTime(2026, 3, 8),
    name: 'Blood Sugar',
    status: 'High',
    value: 118,
    unit: 'mg/dL',
    isCritical: false,
    explanation: 'Sample elevated glucose explanation.',
    dietAdvice: ['Reduce excess sugar intake.'],
    physicalActivityAdvice: ['Aim for regular walking.'],
    generalLifestyleAdvice: ['Track repeated glucose results.'],
    referenceLow: 70,
    referenceHigh: 99,
    sampleType: 'Blood',
    source: 'sample_data',
    fastingRequired: true,
    fastingDurationHours: 8,
    preparationInstructions: const [],
    foodRestrictions: const [],
    medicationRestrictions: const [],
    otherRestrictions: const [],
  ),
  LabTest(
    id: 'sample_3',
    testId: 'total_cholesterol',
    date: '2026-02-20',
    collectedAt: DateTime(2026, 2, 20),
    name: 'Lipid Profile',
    status: 'Normal',
    value: 182,
    unit: 'mg/dL',
    isCritical: false,
    explanation: 'Sample lipid profile summary.',
    dietAdvice: ['Choose more fiber-rich foods.'],
    physicalActivityAdvice: ['Maintain regular activity.'],
    generalLifestyleAdvice: ['Continue healthy habits.'],
    referenceLow: 0,
    referenceHigh: 199,
    sampleType: 'Blood',
    source: 'sample_data',
    fastingRequired: true,
    fastingDurationHours: 9,
    preparationInstructions: const [],
    foodRestrictions: const [],
    medicationRestrictions: const [],
    otherRestrictions: const [],
  ),
  LabTest(
    id: 'sample_4',
    testId: 'hemoglobin',
    date: '2026-02-04',
    collectedAt: DateTime(2026, 2, 4),
    name: 'Hemoglobin',
    status: 'Normal',
    value: 13.9,
    unit: 'g/dL',
    isCritical: false,
    explanation: 'Sample hemoglobin explanation.',
    dietAdvice: ['Include balanced iron-rich foods if appropriate.'],
    physicalActivityAdvice: ['Keep routine activity.'],
    generalLifestyleAdvice: ['Discuss persistent symptoms with a clinician.'],
    referenceLow: 12.0,
    referenceHigh: 17.5,
    sampleType: 'Blood',
    source: 'sample_data',
    fastingRequired: false,
    fastingDurationHours: 0,
    preparationInstructions: const [],
    foodRestrictions: const [],
    medicationRestrictions: const [],
    otherRestrictions: const [],
  ),
];

const trendHeights = [60.0, 90.0, 70.0, 100.0, 85.0, 120.0, 95.0];

const initialChatMessages = [
  ChatMessage(
    text:
        'Hello! I am your health coach bot. Ask me what to eat based on your tests.',
    isBot: true,
  ),
];

const coachReply =
    'Based on your latest labs, choose high-fiber meals, reduce sugar, and drink enough water. I can suggest a daily meal plan if you want.';
