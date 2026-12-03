import '../models/first_aid_guide.dart';

/// The four First Aid categories and all 30 detailed guide identifiers.
const List<FirstAidCategory> firstAidCategories = [
  FirstAidCategory(
    id: 'accidents_injuries',
    title: 'Accidents and Injuries',
    description:
        'Guidance for common injuries, accidents, wounds, burns and other physical harm.',
    iconName: 'medical_services',
    guideIds: [
      'road_traffic_accidents',
      'bleeding_open_wounds',
      'fractures_sprains',
      'head_neck_spinal_injuries',
      'burns_scalds',
      'eye_injuries_chemical_splashes',
      'nosebleeds',
      'dental_injuries_knocked_out_teeth',
    ],
  ),
  FirstAidCategory(
    id: 'medical_emergencies',
    title: 'Medical Emergencies',
    description:
        'Recognising urgent medical conditions and understanding the first steps to take.',
    iconName: 'health_and_safety',
    guideIds: [
      'choking',
      'cardiac_arrest',
      'heart_attack',
      'stroke',
      'seizures',
      'fainting_unconsciousness',
      'breathing_difficulties_asthma',
      'severe_allergic_reactions',
      'low_blood_sugar',
      'high_fever',
      'severe_abdominal_pain',
    ],
  ),
  FirstAidCategory(
    id: 'environmental_emergencies',
    title: 'Environmental Emergencies',
    description:
        'Safety guidance for heat, water-related incidents, bites, stings and environmental hazards.',
    iconName: 'wb_sunny',
    guideIds: [
      'heatstroke_heat_exhaustion',
      'severe_dehydration',
      'drowning_near_drowning',
      'snakebites',
      'dog_animal_bites',
      'scorpion_insect_stings',
      'electric_shock',
      'smoke_inhalation',
    ],
  ),
  FirstAidCategory(
    id: 'poisoning_sudden_illness',
    title: 'Poisoning and Sudden Illness',
    description:
        'Guidance for suspected poisoning, severe digestive illness and circulatory emergencies.',
    iconName: 'warning_amber',
    guideIds: [
      'poisoning_accidental_overdose',
      'severe_diarrhoea_vomiting',
      'shock_circulatory_emergencies',
    ],
  ),
];

/// Complete draft content transcribed from CaringMate_First_Aid_Expanded_30_Guides_Draft.docx.
/// This library is not clinically approved. Qualified Indian emergency-care clinician review is required before publication.
const List<FirstAidGuide> firstAidGuides = [
  FirstAidGuide(
    id: "road_traffic_accidents",
    categoryId: "accidents_injuries",
    title: "Road Traffic Accidents",
    summary: "A road crash may cause several injuries at once.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "A road crash may cause several injuries at once. Visible cuts or bruises do not rule out hidden injury to the head, chest, abdomen, neck, spine or internal organs. Adrenaline can temporarily mask pain, so a person who initially feels well may still need assessment after a significant impact.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Check the scene before approaching: traffic, fire, fuel leaks, unstable vehicles and downed wires can endanger rescuers. Warning signs include heavy bleeding, difficulty breathing, chest or abdominal pain, severe headache, confusion, repeated vomiting, neck or back pain, weakness, numbness, deformity, inability to stand or loss of consciousness.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Make the scene safe only if you can do so without entering danger. Call 112 for a serious crash or any red flag. Give the exact location, number of injured people and hazards. Ask the person to remain still. Do not move them unless there is immediate danger. For severe external bleeding, use clean material and firm direct pressure if safe. Check responsiveness and normal breathing; follow the emergency operator's instructions. Keep the person warm, reassured and monitored until help arrives.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not walk into live traffic, touch electrical wires, approach fire or leaking fuel, or attempt a rescue beyond your training. Do not pull someone from a vehicle, remove a helmet, twist the neck, straighten a limb, or give food, drink or medication. Do not assume a person is uninjured because they can talk or walk.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for serious crashes, heavy bleeding, breathing difficulty, loss of consciousness, suspected head/neck/spinal injury, chest or abdominal trauma, seizure, confusion or deterioration. If unsure, call and describe what you see rather than delaying.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Hospital assessment is important after significant impact, suspected head injury, chest/abdominal injury, fracture, persistent pain, neurological symptoms or loss of consciousness. Internal injuries and concussion symptoms may appear later. Follow the clinician's advice even if the person initially feels better.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "bleeding_open_wounds",
    categoryId: "accidents_injuries",
    title: "Bleeding and Open Wounds",
    summary: "Bleeding ranges from minor cuts to life-threatening blood loss.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Bleeding ranges from minor cuts to life-threatening blood loss. A wound may damage deeper structures such as tendons, nerves or blood vessels even when the skin opening looks small. Puncture wounds and bites carry additional infection risks.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Look for continuous or heavy flow, spurting blood, rapidly soaked clothing or dressings, deep or gaping wounds, an embedded object or amputation. Pale or clammy skin, weakness, dizziness, confusion or collapse can indicate shock.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Use gloves or a clean barrier if available. Apply firm, steady, direct pressure with clean gauze or cloth. Maintain pressure rather than repeatedly lifting the dressing to check. If blood comes through, add material on top and continue pressing. Call 112 for heavy or uncontrolled bleeding. Apply pressure around an embedded object, not on it. Keep the person resting and warm.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not use soil, ash, coffee powder, toothpaste, oils or other home substances. Do not repeatedly remove dressings, probe the wound or pull out embedded objects. Do not delay emergency help to photograph the wound. Do not use an improvised tight tourniquet.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for heavy/uncontrolled bleeding, spurting blood, amputation, major trauma, signs of shock or collapse. Treat worsening weakness or confusion as an emergency.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Clinical assessment is needed for deep, dirty, puncture or bite wounds; wounds with foreign material; wounds over joints or involving hands/face; possible tendon, nerve or vessel injury; and uncertain tetanus protection. A clinician decides whether closure, imaging, antibiotics or tetanus prevention is needed.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "fractures_sprains",
    categoryId: "accidents_injuries",
    title: "Fractures and Sprains",
    summary: "A fracture is a broken bone; a sprain affects ligaments around a joint, and a strain affects muscle or tendon.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "A fracture is a broken bone; a sprain affects ligaments around a joint, and a strain affects muscle or tendon. These injuries can look similar and cannot reliably be distinguished at home. The safest approach is to protect the area, limit movement and arrange assessment when a fracture is possible.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Pain, swelling, bruising, tenderness, difficulty moving or bearing weight, unusual shape, an open wound or a limb that appears shortened may indicate serious injury. Numbness, tingling, a pale/cold/blue hand or foot, or severe worsening pain may indicate nerve or circulation problems.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Stop the activity and help the person rest. Support the injured part in the position found using cushions or folded clothing without forcing it. Remove rings or tight items early if they come off easily. A wrapped cool pack may help swelling. Cover any open wound with a clean dressing without pushing visible bone back. Arrange assessment; call 112 for major trauma or red flags.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not straighten a deformed limb, push bone back, relocate a joint, massage the injury or ask the person to test it by walking. Do not apply ice directly to skin or wrap so tightly that fingers/toes become cold, numb or discoloured.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for open fracture, major deformity, severe trauma, suspected spinal injury, numb/cold/blue limb, severe pain or inability to move safely after a major accident.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "A suspected fracture, dislocation, significant sprain, deformity or persistent pain needs clinical assessment; imaging may be required. Assessment is particularly important for children, older adults, injuries near joints and any change in circulation or sensation.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "head_neck_spinal_injuries",
    categoryId: "accidents_injuries",
    title: "Head, Neck and Spinal Injuries",
    summary: "A blow to the head or forceful movement of the neck/back can injure the brain, spinal cord or surrounding structures.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "A blow to the head or forceful movement of the neck/back can injure the brain, spinal cord or surrounding structures. Serious injury may occur without an obvious wound. Symptoms such as confusion, vomiting or worsening headache can develop later.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Red flags include loss of consciousness, confusion, unusual behaviour, worsening headache, repeated vomiting, seizure, weakness, numbness, poor coordination, difficulty walking, neck/back pain after trauma or difficulty staying awake. High-impact falls, crashes and diving injuries increase concern.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Call 112 for serious injury or any red flag. Ask the person to remain still and support the head in the position found without forcing it. Do not move them unless there is immediate danger or airway care requires it; follow dispatcher instructions. Monitor responsiveness and normal breathing. Note the time and any change in symptoms. Keep them warm and wait for responders.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not shake, sit up, twist or drag the person. Do not remove a helmet unless essential for airway care and you are trained or instructed by emergency professionals. Do not press on a suspected skull fracture or embedded object. Do not give food, drink or medication.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for loss of consciousness, seizure, repeated vomiting, worsening headache, confusion, weakness/numbness, suspected spinal injury, breathing difficulty or a high-impact mechanism with concerning symptoms.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Emergency assessment is required for suspected brain or spinal injury, especially after significant trauma or with neurological symptoms. A clinician may need to assess for concussion, bleeding or spinal injury. Do not use an apparently normal conversation to rule out injury.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "burns_scalds",
    categoryId: "accidents_injuries",
    title: "Burns and Scalds",
    summary: "Burns can result from flame, hot liquids, steam, chemicals, electricity or radiation.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Burns can result from flame, hot liquids, steam, chemicals, electricity or radiation. Damage depends on depth, area, location and cause. Electrical and chemical burns may cause serious injury even when skin changes look limited.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Signs include pain, redness, swelling, blisters, pale/waxy or charred skin, numbness, facial burns, soot around the mouth, hoarse voice or breathing difficulty. A large or deep burn, or a burn involving the face, hands, feet, genitals or major joints, needs urgent assessment.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Make the scene safe and stop contact with the source. For a thermal burn, cool under cool running water for 20 minutes as soon as possible. Remove jewellery and loose clothing near the burn if not stuck. Cover loosely with clean, non-fluffy material. Call 112 for major/deep burns, airway symptoms, electrical/chemical burns or severe injury.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not use ice, butter, toothpaste, oils, powders or home remedies. Do not break blisters or pull away material stuck to skin. Do not apply adhesive dressings directly to the burn. Do not delay emergency help to cool a very large burn if this risks making the person dangerously cold.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for large or deep burns, face/airway burns, suspected inhalation injury, electrical or significant chemical burns, breathing difficulty or collapse.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Hospital assessment is needed for deep, extensive, chemical/electrical burns; burns to sensitive areas or major joints; and burns in children, older adults or people with significant health conditions.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "eye_injuries_chemical_splashes",
    categoryId: "accidents_injuries",
    title: "Eye Injuries and Chemical Splashes",
    summary: "Eye injuries include dust or foreign bodies, blunt impact, sharp objects, high-speed particles and chemical exposure.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Eye injuries include dust or foreign bodies, blunt impact, sharp objects, high-speed particles and chemical exposure. Some can threaten vision. Chemical exposure is time-critical and rinsing should not wait while the product is identified.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Warning signs include eye pain, redness, tearing, light sensitivity, blurred or lost vision, bleeding, inability to open the eye, visible object or chemical exposure. High-speed grinding or drilling injuries can penetrate the eye even if the wound is tiny.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "For a chemical splash, immediately rinse with clean gently flowing water and continue while arranging urgent medical advice. Remove contact lenses if they come out easily during rinsing. For blunt injury, protect the eye without pressure. For an embedded object or penetrating injury, keep the person still and arrange emergency care.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not rub, press or massage the eye. Do not try to remove an embedded object with fingers or tweezers. Do not put ointments or neutralising chemicals into the eye. Do not delay rinsing to search for the product label.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for penetrating injury, sudden vision loss, severe trauma, serious chemical exposure or associated head injury/collapse.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Urgent eye-care assessment is needed for chemical exposure, vision changes, severe pain, suspected embedded foreign body or high-speed injury. Prompt treatment can reduce the risk of permanent damage.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "nosebleeds",
    categoryId: "accidents_injuries",
    title: "Nosebleeds",
    summary: "A nosebleed occurs when small blood vessels inside the nose bleed.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "A nosebleed occurs when small blood vessels inside the nose bleed. Many are minor, but persistent or heavy bleeding can follow injury, medication effects or an underlying condition.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Blood may come from one or both nostrils. Concerning signs include heavy flow, weakness, dizziness, faintness, breathing difficulty, bleeding after a significant head/face injury or bleeding that continues despite sustained pressure.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Sit upright and lean slightly forward. Breathe through the mouth. Pinch the soft part of the nose continuously for 10–15 minutes without releasing to check. Spit out blood that reaches the mouth. Seek urgent advice if bleeding continues or is heavy.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not tilt the head back, lie flat, pack tissue deep into the nose, blow the nose or repeatedly release pressure to check. Do not ignore bleeding after significant injury or in someone taking blood-thinning medication.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for severe bleeding with collapse, breathing difficulty, major trauma or signs of shock. Seek urgent medical help if bleeding is heavy or does not stop after sustained pressure.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Medical assessment is needed for persistent or recurrent bleeding, bleeding after head/face injury, suspected broken nose, or bleeding in someone with a bleeding disorder or blood-thinning medication.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "dental_injuries_knocked_out_teeth",
    categoryId: "accidents_injuries",
    title: "Dental Injuries and Knocked-out Teeth",
    summary: "Dental injuries may involve a chipped, fractured, displaced or knocked-out tooth, as well as cuts to lips, gums or jaw injury.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Dental injuries may involve a chipped, fractured, displaced or knocked-out tooth, as well as cuts to lips, gums or jaw injury. A knocked-out permanent tooth needs urgent dental attention.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Look for a missing or loose tooth, visible fracture, bleeding gums, severe tooth pain, swelling, altered bite, jaw pain or facial trauma. Difficulty breathing or swallowing, major facial injury or uncontrolled bleeding indicates a wider emergency.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "For mouth bleeding, apply gentle pressure with clean gauze. Arrange urgent dental care. If a permanent tooth is knocked out, pick it up by the crown, not the root; do not scrub it and get immediate dental advice about safe transport/storage. Do not manipulate a loose or displaced tooth.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not reinsert a baby tooth. Do not scrub the root, scrape the tooth, wrap it dry in tissue or delay dental care. Do not force a tooth back into position. Do not move a suspected jaw fracture.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for major facial trauma, airway/swallowing difficulty, uncontrolled bleeding, loss of consciousness or suspected serious jaw injury.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Urgent dental assessment is required for a knocked-out, displaced or fractured permanent tooth. Medical assessment is needed when jaw fracture, head injury or significant soft-tissue damage is possible.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "choking",
    categoryId: "medical_emergencies",
    title: "Choking",
    summary: "Choking occurs when food or another object partly or completely blocks airflow.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Choking occurs when food or another object partly or completely blocks airflow. A person with a partial blockage may still cough or speak; severe obstruction can quickly cause collapse. Techniques differ for adults, children and infants.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Mild obstruction may involve effective coughing and ability to speak or breathe. Severe obstruction may involve inability to speak, breathe or cough effectively, silent attempts to cough, distress, colour change or collapse.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Encourage effective coughing if the person can cough. For severe choking, call 112 or ask someone to call. Give age-appropriate choking first aid only if trained or following dispatcher instructions. If the person becomes unresponsive, follow dispatcher guidance for CPR/emergency response. Remove an object from the mouth only if it is clearly visible.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not perform blind finger sweeps, give water or food, or strike the back of someone coughing effectively. Do not use adult techniques on infants. Do not delay emergency help while searching for online instructions.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for severe choking, inability to breathe/speak/cough, colour change, collapse or persistent breathing difficulty.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Medical assessment is advisable after severe choking or if cough, wheeze, pain, swallowing difficulty or breathing symptoms continue.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "cardiac_arrest",
    categoryId: "medical_emergencies",
    title: "Cardiac Arrest",
    summary: "Cardiac arrest occurs when the heart suddenly stops pumping blood effectively.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Cardiac arrest occurs when the heart suddenly stops pumping blood effectively. The person becomes unresponsive and is not breathing normally. Immediate emergency activation, CPR and an AED, when available, offer the best chance of survival.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "The person suddenly collapses, does not respond and is not breathing normally or is only gasping. Occasional gasps are not normal breathing. Do not spend time trying to diagnose the cause.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Call 112 immediately and use speakerphone if possible. Ask someone to bring an AED if available. Start chest compressions and use the AED as soon as possible, following its voice prompts and dispatcher instructions. Continue until the person shows signs of life, trained help takes over or you cannot continue.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not delay calling 112, mistake gasping for normal breathing, leave the person alone to fetch an AED if another person can do it, or stop CPR unnecessarily. Follow AED prompts and ensure nobody touches the person during analysis/shock.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 immediately whenever cardiac arrest is suspected.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Every suspected cardiac arrest requires emergency hospital care and monitoring, even if responsiveness returns. The cause must be identified and treated.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "heart_attack",
    categoryId: "medical_emergencies",
    title: "Heart Attack",
    summary: "A heart attack occurs when blood flow to part of the heart is blocked.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "A heart attack occurs when blood flow to part of the heart is blocked. It differs from cardiac arrest, although a heart attack can lead to cardiac arrest. Symptoms vary and may be less typical in women, older adults and people with diabetes.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Possible signs include chest pressure or discomfort, pain spreading to an arm, shoulder, back, neck or jaw, breathlessness, cold sweat, nausea, unusual tiredness, light-headedness or faintness. Symptoms may be mild or intermittent.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Call 112 promptly for suspected heart attack. Stop exertion and help the person rest in a comfortable position. Loosen tight clothing, reassure them and monitor breathing and responsiveness. Follow dispatcher advice and the person's own clinician-provided plan. Be ready to begin CPR/AED response if they become unresponsive and are not breathing normally.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not let the person drive themselves, walk around to test symptoms or wait for pain to pass. Do not give someone else's medication or recommend medicine without checking dispatcher/clinician advice and contraindications. Do not dismiss symptoms because pain is not severe.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 immediately for possible heart attack symptoms, especially chest discomfort with breathlessness, sweating, nausea, faintness or spreading pain.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "All suspected heart attacks need urgent hospital assessment, including ECG and clinician-directed treatment. Rapid assessment matters even if symptoms improve.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "stroke",
    categoryId: "medical_emergencies",
    title: "Stroke",
    summary: "A stroke occurs when blood flow to part of the brain is interrupted or a blood vessel bleeds.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "A stroke occurs when blood flow to part of the brain is interrupted or a blood vessel bleeds. Brain injury can progress quickly. Symptoms that disappear may still represent a transient ischaemic attack and need urgent assessment.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Use FAST: Face—one side may droop; Arms—one arm may be weak or drift; Speech—speech may be slurred or confusing; Time—call 112. Other sudden signs include vision loss, severe imbalance, one-sided numbness/weakness or a sudden severe headache.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Call 112 immediately and note when the person was last known to be well. Keep them safe and comfortable, monitor breathing and responsiveness, and follow the operator's instructions. If drowsy or having swallowing difficulty, give nothing by mouth. Gather medication history only if it does not delay help.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not wait to see whether symptoms improve, give food or drink, give aspirin or other medication unless emergency clinicians direct it, or allow the person to drive. Do not assume symptoms are harmless because they resolve.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 immediately for any sudden FAST sign or other possible stroke symptom, even if it lasts only a few minutes and disappears.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Immediate hospital assessment is essential. Brain imaging is needed to distinguish blocked-vessel stroke from bleeding because treatments differ. Record onset/last-known-well time.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "seizures",
    categoryId: "medical_emergencies",
    title: "Seizures",
    summary: "A seizure is a temporary episode caused by abnormal electrical activity in the brain.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "A seizure is a temporary episode caused by abnormal electrical activity in the brain. Some involve shaking; others look like staring, unusual movements or brief loss of awareness. Many end on their own, but some circumstances require emergency help.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Signs can include sudden stiffening or rhythmic jerking, staring, loss of awareness, unusual repetitive movements or confusion afterward. Time the episode. A first seizure, repeated seizures or breathing problems are especially concerning.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Move nearby hard or sharp objects away. Cushion the head if possible. Loosen tight clothing around the neck. Time the seizure and stay with the person. When movements stop, check breathing; if breathing normally, place them on their side when safe and stay until fully alert. Call 112 when emergency criteria apply.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not restrain the person, put fingers or objects in their mouth, force the jaw open, or give food/drink/medicine during the seizure. Do not crowd them or leave them alone immediately afterward.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for a first seizure, a seizure lasting 5 minutes or longer, repeated seizures without recovery, injury, breathing difficulty, seizure in water, pregnancy, diabetes with loss of consciousness or failure to recover normally.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Medical assessment is required for a first seizure, prolonged/repeated seizure, injury, unusual symptoms or incomplete recovery. Follow an existing clinician-provided seizure action plan only.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "fainting_unconsciousness",
    categoryId: "medical_emergencies",
    title: "Fainting and Unconsciousness",
    summary: "Fainting is a brief loss of consciousness, often with spontaneous recovery.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Fainting is a brief loss of consciousness, often with spontaneous recovery. Persistent unconsciousness, injury or abnormal breathing may indicate a life-threatening condition. A bystander should assess responsiveness and breathing rather than assume the person has simply fainted.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "The person may feel hot, dizzy, nauseated, weak or have blurred vision before fainting. Red flags include ongoing unresponsiveness, abnormal breathing, chest pain, breathlessness, severe headache, seizure, injury, pregnancy, diabetes or slow/incomplete recovery.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Make the area safe. Check responsiveness and normal breathing. If unconscious, call 112 and follow the operator's directions. If breathing normally, protect the airway and monitor continuously; use the recovery position when appropriate and safe. If not breathing normally, begin CPR/AED response as directed. If fully recovered, keep resting and arrange assessment if the cause is unclear or symptoms recur.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not slap, shake, splash water on or force the person to stand. Do not give food, drink or tablets to someone not fully alert and able to swallow. Do not leave an unconscious person alone.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for ongoing unconsciousness, abnormal breathing, chest pain, severe breathlessness, seizure, serious injury, pregnancy with collapse or failure to recover promptly.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Medical assessment is needed for unexplained or repeated fainting, fainting during exercise, associated palpitations/chest pain, injury or concerning medical history.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "breathing_difficulties_asthma",
    categoryId: "medical_emergencies",
    title: "Breathing Difficulties and Asthma",
    summary: "Breathlessness may be caused by asthma, infection, allergy, heart disease, choking or other conditions.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Breathlessness may be caused by asthma, infection, allergy, heart disease, choking or other conditions. A known asthma diagnosis does not mean every episode is safe to manage at home. Severe breathing difficulty can deteriorate rapidly.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Warning signs include struggling to breathe, speaking only a few words, very fast breathing, chest tightness, wheezing or a very quiet chest, blue/grey lips, exhaustion, confusion, collapse or poor response to the person's prescribed reliever.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Call 112 for severe or worsening symptoms. Help the person sit in a position that makes breathing easier. Help them use their own prescribed reliever inhaler and spacer according to their written action plan or dispatcher instructions. Stay with them, monitor breathing and follow emergency advice.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not make them lie flat if it worsens breathing, use another person's prescription, rely on steam or home remedies, or delay emergency help while trying repeated unverified treatments. Absence of wheezing does not prove the attack is mild.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for severe breathlessness, difficulty speaking, blue/grey colour, exhaustion, confusion, collapse or symptoms not improving according to their plan.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Urgent assessment is needed for a first severe episode, poor response to reliever, recurrent symptoms, night-time worsening or any emergency red flag.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "severe_allergic_reactions",
    categoryId: "medical_emergencies",
    title: "Severe Allergic Reactions",
    summary: "Anaphylaxis is a rapid, potentially life-threatening allergic reaction that can affect breathing and circulation.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Anaphylaxis is a rapid, potentially life-threatening allergic reaction that can affect breathing and circulation. It may follow food, medicines, insect stings or other triggers. A skin rash may occur but is not always present.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Warning signs include swelling of tongue or throat, hoarse voice, difficulty breathing, wheeze, persistent dizziness, collapse or rapidly developing symptoms affecting more than one body system after exposure.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Call 112 immediately. If the person has their own prescribed adrenaline/epinephrine auto-injector, help them use it according to device instructions and their action plan. Keep them lying flat if tolerated; if breathing is difficult, use a supported position that helps breathing. Do not let them stand or walk. Monitor breathing and follow dispatcher directions.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not wait for a rash, rely on antihistamines alone, make the person stand or walk, or delay emergency help after using an auto-injector. Do not use someone else's medication unless directed by emergency professionals.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 immediately for suspected anaphylaxis, throat/tongue swelling, breathing difficulty, faintness or collapse after possible allergen exposure.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Hospital assessment and observation are required after suspected anaphylaxis even if symptoms improve, because symptoms can return and further treatment may be needed.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "low_blood_sugar",
    categoryId: "medical_emergencies",
    title: "Low Blood Sugar (Hypoglycaemia)",
    summary: "Hypoglycaemia means blood glucose is below the person's safe range.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Hypoglycaemia means blood glucose is below the person's safe range. It commonly affects people using insulin or certain diabetes medicines, but symptoms and severity vary. Severe low blood sugar can cause confusion, seizures or unconsciousness.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Early signs can include sweating, shaking, hunger, palpitations, headache, irritability or unusual behaviour. Serious signs include confusion, inability to cooperate, seizure, unconsciousness or inability to swallow safely.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "If fully awake and able to swallow, follow the person's diabetes plan and use an appropriate fast-acting glucose source. Recheck as directed by that plan and seek help if there is no improvement. If drowsy, seizing or unconscious, call 112, put nothing in the mouth and monitor breathing. Use prescribed glucagon only by someone instructed to do so.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Never put food, drink, sugar or tablets in the mouth of someone unconscious, seizing or unable to swallow safely. Do not force food or leave them alone. Do not invent a glucose-treatment dose in the app.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for unconsciousness, seizure, inability to swallow, severe confusion, injury or symptoms that do not improve promptly under the person's plan.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Medical assessment is needed if recovery is incomplete, episodes recur, the person has no known diabetes or the cause is uncertain. A clinician may need to review medication and underlying illness.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "high_fever",
    categoryId: "medical_emergencies",
    title: "High Fever and Fever-related Emergencies",
    summary: "Fever is often a response to infection, but seriousness depends on age, symptoms and underlying health.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Fever is often a response to infection, but seriousness depends on age, symptoms and underlying health. A high temperature alone does not always indicate a life-threatening emergency; overall condition and red flags matter.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Concerning signs include difficulty breathing, confusion, unusual drowsiness, stiff neck, seizure, severe headache, a rash that does not fade under pressure, severe dehydration, persistent vomiting or a very unwell appearance. Fever in a very young infant requires prompt medical advice.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Measure temperature if a thermometer is available, but do not delay care to obtain one. Keep the person comfortably dressed in a normally cool room. Offer fluids only if fully alert and able to swallow. Seek medical advice based on age and symptoms. Call 112 for seizure, unresponsiveness, severe breathing difficulty or collapse.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not use ice baths, alcohol rubs, extreme cooling or unprescribed medicines. Do not give medicines unsuitable for the person's age, weight or medical history. Do not force fluids into someone drowsy or vomiting.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for seizure, unresponsiveness, severe confusion, breathing difficulty, collapse or other life-threatening symptoms. Seek prompt clinical advice for fever in a very young infant or a seriously unwell person.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Urgent assessment is needed for fever with red flags, persistent/worsening fever, dehydration, vulnerable age groups or significant underlying conditions.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "severe_abdominal_pain",
    categoryId: "medical_emergencies",
    title: "Severe Abdominal Pain",
    summary: "Abdominal pain can arise from digestive, urinary, reproductive or vascular problems.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Abdominal pain can arise from digestive, urinary, reproductive or vascular problems. Some causes need urgent surgery or other time-sensitive treatment. First aid should focus on red flags and arranging assessment rather than guessing the cause.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Red flags include sudden severe pain, a hard or swollen abdomen, fainting, persistent vomiting, blood in vomit or stool, black stool, high fever, inability to pass urine, pregnancy or possible pregnancy with pain/bleeding, chest pain or rapid worsening.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Help the person rest in a comfortable position. Arrange urgent assessment for severe, persistent or worsening pain. Note when it began, where it is, whether it moves, associated vomiting/fever, medicines and relevant history. Call 112 if the person collapses, becomes confused, has severe bleeding or deteriorates.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not press deeply on the abdomen, give laxatives, apply strong heat, or offer food if emergency surgery may be needed. Do not give someone else's medication or delay assessment to try home remedies.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for collapse, shock signs, severe sudden pain with deterioration, major bleeding, breathing difficulty or other life-threatening symptoms.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Severe, persistent, worsening or unexplained abdominal pain needs prompt hospital evaluation, especially with fever, vomiting, pregnancy possibility, blood, older age or significant medical history.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "heatstroke_heat_exhaustion",
    categoryId: "environmental_emergencies",
    title: "Heatstroke and Heat Exhaustion",
    summary: "Heat illness occurs when the body cannot cope with heat exposure.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Heat illness occurs when the body cannot cope with heat exposure. Heat exhaustion may progress to heatstroke. Heatstroke is life-threatening and can affect brain function and circulation.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Heat exhaustion can cause heavy sweating, weakness, headache, dizziness, nausea and cramps. Heatstroke warning signs include confusion, unusual behaviour, collapse, seizure or very high body temperature. Sweating may be present or absent; do not wait for a thermometer if serious signs appear.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Move the person to shade or a cooler place if safe. Remove excess outer clothing. Begin active cooling with cool water, fanning and cool packs while someone calls 112 for suspected heatstroke. Give small sips of water only if fully alert and not vomiting. Monitor breathing and responsiveness.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not give fluids to a confused, unconscious or vomiting person. Do not use alcohol rubs or rely on fever medicines. Do not delay emergency care to try home remedies or leave the person in a hot environment.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 immediately for confusion, collapse, seizure, altered behaviour or suspected heatstroke. Call for severe symptoms or rapid deterioration.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Suspected heatstroke always needs emergency hospital treatment even if cooling improves the person. Heat exhaustion needs assessment if symptoms are severe, persistent or not improving promptly.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "severe_dehydration",
    categoryId: "environmental_emergencies",
    title: "Severe Dehydration",
    summary: "Dehydration occurs when fluid losses exceed intake.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Dehydration occurs when fluid losses exceed intake. In India it may follow heat exposure, fever, vomiting or diarrhoea. Severe dehydration can impair circulation and consciousness, particularly in infants, older adults and people with chronic illness.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Signs may include intense thirst, dry mouth, reduced or dark urine, sunken eyes, dizziness, unusual sleepiness, rapid breathing, inability to keep fluids down, confusion or collapse. In infants, poor feeding, fewer wet nappies or unusual drowsiness are concerning.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "If awake and able to swallow, use correctly prepared oral rehydration solution (ORS) in small, frequent sips. Continue breastfeeding for infants. Seek prompt advice for persistent fluid loss or vulnerable people. Call 112 for confusion, collapse, severe weakness or inability to drink safely.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not guess ORS proportions or use an incorrectly mixed solution. Do not give fluids by mouth to someone unconscious, very drowsy or unable to swallow. Do not rely on soft drinks as a substitute for ORS. Do not delay care for severe signs.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for collapse, confusion, shock signs, severe weakness or impaired consciousness. Seek urgent care for inability to retain fluids or severe dehydration signs.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Hospital treatment may be required for severe dehydration, shock, persistent vomiting, reduced consciousness, infants with concerning signs or people unable to rehydrate orally.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "drowning_near_drowning",
    categoryId: "environmental_emergencies",
    title: "Drowning and Near-drowning",
    summary: "Drowning is respiratory impairment caused by submersion or immersion in liquid.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Drowning is respiratory impairment caused by submersion or immersion in liquid. Breathing problems may worsen after rescue. Rescuers must not become additional victims.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Warning signs include difficulty breathing, persistent coughing, unusual tiredness or sleepiness, confusion, chest discomfort, blue/grey colour, vomiting or unconsciousness after water exposure. Any loss of consciousness or breathing difficulty is an emergency.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Do not enter unsafe water. Call 112 and use a safe reach-or-throw aid from land if possible. Once the person is out and the scene is safe, check responsiveness and normal breathing. Follow dispatcher instructions; if not breathing normally, begin CPR/rescue-breath response only within your training and current guidance. Keep monitoring until help arrives.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not attempt an untrained water rescue in dangerous conditions, hang the person upside down, press the abdomen to drain water or delay CPR/emergency help. Do not assume the person is fine because they briefly recover.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for suspected drowning with breathing difficulty, unconsciousness, confusion or other symptoms. If in doubt after submersion, seek emergency advice.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Medical evaluation is needed after a significant submersion event, especially with cough, breathlessness, chest symptoms, confusion or loss of consciousness.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "snakebites",
    categoryId: "environmental_emergencies",
    title: "Snakebites",
    summary: "Snakebites may cause local injury or venom effects affecting blood, nerves, muscles or breathing.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Snakebites may cause local injury or venom effects affecting blood, nerves, muscles or breathing. In India, prompt hospital assessment is essential because symptoms may be delayed and treatment may include antivenom and observation.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Look for bite marks, pain/swelling, bruising, bleeding, vomiting, abdominal pain, weakness, drooping eyelids, difficulty speaking or swallowing, breathing difficulty or collapse. Do not use the appearance of the snake or bite mark to decide it is harmless.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Move away from the snake without trying to catch it. Keep the person calm and still; minimise walking and movement. Remove rings, watches or tight items near the affected limb. Support the limb comfortably and arrange immediate transport to hospital. Call 112 if severe symptoms or safe transport is unavailable.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not cut, suck, burn, ice, massage or electrically shock the bite. Do not apply tight tourniquets or traditional substances. Do not try to catch or kill the snake. Do not wait for symptoms before seeking hospital care.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for suspected serious bite, breathing/swallowing difficulty, collapse, rapid deterioration or when emergency transport is needed. Any suspected snakebite requires urgent hospital evaluation.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "All suspected snakebites should be assessed urgently in hospital, even if the person initially feels well. Observation and antivenom decisions belong to clinicians.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "dog_animal_bites",
    categoryId: "environmental_emergencies",
    title: "Dog and Animal Bites",
    summary: "Animal bites can break skin, damage deeper tissue and introduce bacteria.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Animal bites can break skin, damage deeper tissue and introduce bacteria. Some exposures transmit rabies, which is preventable with prompt post-exposure care but is extremely serious once symptoms develop. The animal's appearance cannot reliably rule out risk.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Check for puncture wounds, scratches, bleeding, swelling, pain, tissue damage and bites to the face, head, hands or genitals. Establish whether skin was broken or saliva contacted broken skin or mucous membranes. A bite from an unknown animal needs prompt assessment.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Move away from the animal safely. Wash and flush a wound thoroughly with soap and running water for about 15 minutes as soon as possible. Cover loosely with a clean dressing and seek same-day medical care for rabies risk assessment, vaccination/immunoglobulin decisions, tetanus and infection care. Control heavy bleeding with direct pressure while arranging emergency help.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not apply chilli, oil, soil, turmeric, acids or irritants. Do not close or tightly seal a bite wound yourself. Do not delay care while trying to find the animal or its vaccination record. Do not assume a small scratch is risk-free.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for severe bleeding, major tissue injury, face/neck injury with airway concerns, collapse or life-threatening trauma. Any skin-breaking bite needs prompt medical assessment even if 112 is not required.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Prompt clinical assessment is needed for any bite or scratch that breaks skin or saliva exposure to broken skin/mucosa. A clinician determines rabies prophylaxis, tetanus prevention, wound care and infection treatment.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "scorpion_insect_stings",
    categoryId: "environmental_emergencies",
    title: "Scorpion and Insect Stings",
    summary: "Most insect stings cause local pain and swelling, but some people develop anaphylaxis.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Most insect stings cause local pain and swelling, but some people develop anaphylaxis. Scorpion stings can cause more serious systemic effects, with risk varying by species, age and location. Do not assume every sting is minor.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Local symptoms include pain, redness, itching and swelling. Emergency warning signs include widespread hives, face/tongue/throat swelling, wheeze, breathing difficulty, faintness, repeated vomiting, severe sweating, unusual movements or collapse.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Move away from the source. Remove a visible bee stinger promptly without delaying care. Wash the area and use a wrapped cool pack for local discomfort. Watch for systemic symptoms. Seek urgent advice for suspected scorpion sting, multiple stings, a sting in the mouth/throat or symptoms beyond a small local reaction. Call 112 for severe symptoms.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not cut, suck, squeeze or burn the sting site. Do not apply chemicals or tight bands. Do not ignore spreading symptoms or breathing difficulty. Do not delay emergency help to identify the insect.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for breathing difficulty, throat swelling, collapse, severe allergic reaction or serious systemic symptoms. Seek urgent care for suspected scorpion envenomation, especially in children.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Hospital assessment is needed for systemic symptoms, suspected scorpion envenomation, multiple stings with illness or any anaphylaxis.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "electric_shock",
    categoryId: "environmental_emergencies",
    title: "Electric Shock",
    summary: "Electric shock can cause burns, abnormal heart rhythms, respiratory arrest, muscle injury and falls.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Electric shock can cause burns, abnormal heart rhythms, respiratory arrest, muscle injury and falls. Skin may show little damage even when internal effects are serious. Never touch a person while they remain in contact with a live source.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Possible signs include inability to release the source, burns, muscle spasm, chest pain, palpitations, confusion, loss of consciousness, breathing difficulty or fall injury. High-voltage exposure and lightning are especially dangerous.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Do not touch the person until electricity is safely switched off at the source. Call 112 for serious exposure. Once safe, check responsiveness and normal breathing. Follow dispatcher guidance; if not breathing normally, begin CPR/AED response if trained and safe. Cover burns loosely and monitor until help arrives.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not touch a person or object in contact with live electricity. Do not use wet objects or approach downed wires. Do not assume a small burn means minor injury. Do not delay assessment after significant exposure.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for high-voltage exposure, loss of consciousness, chest symptoms, breathing difficulty, burns, lightning strike or significant fall injury.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Medical assessment is recommended after electrical shock, particularly with symptoms, burns, pregnancy, heart disease, high-voltage exposure or loss of consciousness.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "smoke_inhalation",
    categoryId: "environmental_emergencies",
    title: "Smoke Inhalation",
    summary: "Smoke contains hot gases and toxic substances that can injure the airway and lungs.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Smoke contains hot gases and toxic substances that can injure the airway and lungs. Symptoms may worsen after leaving the fire scene. Enclosed-space exposure is particularly concerning even if the person initially appears stable.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Warning signs include cough, hoarse voice, soot around nose or mouth, facial burns, headache, dizziness, nausea, confusion, breathlessness, chest tightness or collapse. A person rescued from an enclosed fire may need assessment despite few visible signs.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Do not enter a smoke-filled building. Move the person to fresh air only if this can be done without exposing yourself. Call 112 for significant exposure or symptoms. Keep the person at rest, monitor breathing and responsiveness, and follow responder instructions.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not re-enter the building, expose yourself to smoke or assume the person is safe because they can speak. Do not give food/drink to someone confused or drowsy. Do not delay care for home remedies.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for enclosed-space exposure, breathing symptoms, hoarseness, facial burns, confusion, collapse or suspected toxic gas exposure.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Hospital assessment is needed after significant enclosed-space smoke exposure or any respiratory, neurological or cardiac symptoms.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "poisoning_accidental_overdose",
    categoryId: "poisoning_sudden_illness",
    title: "Poisoning and Accidental Overdose",
    summary: "Poisoning can occur when a person swallows, inhales, injects or absorbs a harmful substance through skin or eyes.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Poisoning can occur when a person swallows, inhales, injects or absorbs a harmful substance through skin or eyes. Sources include medicines, cleaning products, pesticides, fuels, gases and unknown substances. Symptoms may be delayed, so waiting for illness can be dangerous.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Possible signs include nausea, vomiting, abdominal pain, burns around the mouth, unusual smell, drowsiness, confusion, agitation, abnormal breathing, seizures or collapse. A person may have no symptoms initially. Keep packaging or labels for clinicians if safe.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Protect yourself from exposure. If fumes are involved, move to fresh air only if safe. For skin/eye contact, avoid further contact and follow poison/emergency professional advice; rinse exposed areas with clean water when appropriate. Call 112 for severe symptoms and obtain prompt professional poison/medical advice for any suspected significant ingestion. Keep the container and note time/amount if known.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not induce vomiting. Do not give milk, oil, salt water, food, drink or home antidotes unless a poison specialist/clinician directs it. Do not neutralise chemicals with another chemical. Do not touch contaminated substances without protection. Do not wait for symptoms after a potentially dangerous exposure.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for breathing difficulty, seizure, unconsciousness, severe confusion, collapse or serious exposure. Any suspected significant poisoning or overdose needs prompt professional advice even if the person feels well.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Professional assessment is needed for suspected significant poisoning, unknown substance, medication overdose, pesticide/chemical exposure, intentional ingestion or any symptoms. Clinicians decide observation, tests and treatment.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "severe_diarrhoea_vomiting",
    categoryId: "poisoning_sudden_illness",
    title: "Severe Diarrhoea and Vomiting",
    summary: "Repeated diarrhoea and vomiting can cause fluid and electrolyte loss.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Repeated diarrhoea and vomiting can cause fluid and electrolyte loss. Causes range from short-lived infections to serious illness. Infants, older adults, pregnant people and those with chronic disease can become unwell more quickly. First aid aims to support safe hydration and recognise danger signs.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Warning signs include very little urine, intense thirst, dry mouth, sunken eyes, unusual sleepiness, dizziness, inability to keep fluids down, blood in stool or vomit, severe abdominal pain, high fever, confusion or collapse. In children, poor feeding, fewer wet nappies or lethargy are concerning.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "If fully awake and able to swallow, offer correctly prepared ORS in small, frequent sips. Continue breastfeeding and age-appropriate feeding where possible. Use safe drinking water and hand hygiene. Seek medical advice if symptoms are severe, persistent or involve a vulnerable person. Call 112 for collapse, confusion or signs of shock.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not guess ORS measurements or use unsafe water. Do not give anything by mouth to someone unconscious or unable to swallow. Do not use antibiotics or anti-diarrhoeal medicines without medical advice, especially for children or bloody diarrhoea. Do not delay care for dehydration or blood.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 for collapse, confusion, severe weakness, shock signs or impaired consciousness. Seek urgent clinical care for blood, severe pain, persistent vomiting or inability to drink.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Hospital treatment may be needed for severe dehydration, blood in stool/vomit, persistent inability to keep fluids down, high fever, severe abdominal pain or deterioration, especially in infants and older adults.",
        ],
      ),
    ],
  ),
  FirstAidGuide(
    id: "shock_circulatory_emergencies",
    categoryId: "poisoning_sudden_illness",
    title: "Shock and Circulatory Emergencies",
    summary: "Shock is a life-threatening condition in which organs do not receive enough blood flow and oxygen.",
    sections: [
      FirstAidSection(
        type: FirstAidSectionType.emergencyOverview,
        paragraphs: [
          "Shock is a life-threatening condition in which organs do not receive enough blood flow and oxygen. It can result from severe bleeding, allergic reaction, serious infection, burns, heart problems or other causes. It is not the same as emotional shock.",
        ],
        importantNote: "First aid is temporary help and does not replace professional care.",
      ),
      FirstAidSection(
        type: FirstAidSectionType.warningSigns,
        paragraphs: [
          "Warning signs may include pale, cold or clammy skin, rapid breathing, a weak or fast pulse, severe weakness, dizziness, thirst, confusion, agitation, fainting or collapse. Not every person shows all signs. Sudden change in alertness or breathing is especially concerning.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.immediateActions,
        paragraphs: [
          "Call 112 immediately. Help the person rest in a comfortable position if safe and tolerated; avoid unnecessary movement. Address an obvious cause only within basic first-aid ability, such as direct pressure for external bleeding or supporting the person's prescribed emergency plan. Keep them warm, monitor breathing and responsiveness, and follow dispatcher instructions.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.whatNotToDo,
        paragraphs: [
          "Do not give food, drink or oral medication. Do not make the person stand or walk. Do not delay emergency help while trying to identify the cause. Do not raise legs if this causes pain, worsens breathing or may aggravate an injury.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.callEmergencyServices,
        paragraphs: [
          "Call 112 immediately for suspected shock, collapse, altered consciousness, severe bleeding, breathing difficulty or rapid deterioration.",
        ],
      ),
      FirstAidSection(
        type: FirstAidSectionType.hospitalTreatment,
        paragraphs: [
          "Shock always requires emergency hospital treatment and monitoring. Clinicians must identify and treat the underlying cause; apparent improvement does not remove the need for assessment.",
        ],
      ),
    ],
  ),
];

/// Finds a category using its unique identifier.
FirstAidCategory? firstAidCategoryById(String id) {
  for (final category in firstAidCategories) {
    if (category.id == id) return category;
  }
  return null;
}

/// Finds a guide using its unique identifier.
FirstAidGuide? firstAidGuideById(String id) {
  for (final guide in firstAidGuides) {
    if (guide.id == id) return guide;
  }
  return null;
}

/// Returns all guides belonging to a category, preserving category order.
List<FirstAidGuide> guidesForCategory(String categoryId) {
  final category = firstAidCategoryById(categoryId);
  if (category == null) return [];

  return category.guideIds
      .map(firstAidGuideById)
      .whereType<FirstAidGuide>()
      .toList();
}
