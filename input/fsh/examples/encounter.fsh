// NzEncounter examples - each shows how class / serviceType / type are populated,
// with the reason or clinical activity carried separately (reasonCode, Procedure, Immunization).
// type is omitted where it would only restate class or serviceType (e.g. single procedure or immunisation encounters).

//=== GP visit for flu/respiratory illness ===
Instance: encounter-gp-consultation
InstanceOf: NzEncounter
Description: "GP visit for flu/respiratory illness: class AMB | serviceType General practice service | type Consultation, with influenza-like illness as the reason"
Usage: #example

* status = #finished
* class = http://terminology.hl7.org/CodeSystem/v3-ActCode#AMB "ambulatory"
* type = http://snomed.info/sct#1237136005 "Consultation with patient"
* serviceType = http://snomed.info/sct#788007007 "General practice service"
* subject = Reference(Patient/patient-nhi)
* period.start = "2026-06-15T09:30:00+12:00"
* period.end = "2026-06-15T09:45:00+12:00"
* reasonCode = http://snomed.info/sct#95891005 "Influenza-like illness"


//=== Orthopaedic outpatient follow-up ===
Instance: encounter-orthopaedic-follow-up
InstanceOf: NzEncounter
Description: "Orthopaedic outpatient follow-up: class AMB | serviceType Hospital-based orthopaedic outpatient service | type Follow-up encounter"
Usage: #example

* status = #finished
* class = http://terminology.hl7.org/CodeSystem/v3-ActCode#AMB "ambulatory"
* type = http://snomed.info/sct#390906007 "Follow-up encounter"
* serviceType = http://snomed.info/sct#659831000210108 "Hospital-based orthopaedic outpatient service"
* subject = Reference(Patient/patient-nhi)
* period.start = "2026-09-08T10:00:00+12:00"
* period.end = "2026-09-08T10:20:00+12:00"


//=== Colonoscopy ===
Instance: encounter-colonoscopy
InstanceOf: NzEncounter
Description: "Colonoscopy: class AMB | serviceType Endoscopy service | no type, with the colonoscopy represented as a Procedure"
Usage: #example

* status = #finished
* class = http://terminology.hl7.org/CodeSystem/v3-ActCode#AMB "ambulatory"
* serviceType = http://snomed.info/sct#310030000 "Endoscopy service"
* subject = Reference(Patient/patient-nhi)
* period.start = "2026-07-02T08:00:00+12:00"
* period.end = "2026-07-02T11:00:00+12:00"

Instance: procedure-colonoscopy
InstanceOf: Procedure
Description: "Colonoscopy performed during encounter-colonoscopy"
Usage: #example

* status = #completed
* code = http://snomed.info/sct#73761001 "Colonoscopy"
* subject = Reference(Patient/patient-nhi)
* encounter = Reference(Encounter/encounter-colonoscopy)
* performedDateTime = "2026-07-02T09:15:00+12:00"


//=== Cataract surgery ===
// class is SS when admitted as day surgery; AMB if genuinely outpatient without admission
Instance: encounter-cataract-surgery
InstanceOf: NzEncounter
Description: "Cataract surgery admitted as day surgery: class SS | serviceType Ophthalmology service | no type, with the cataract surgery represented as a Procedure"
Usage: #example

* status = #finished
* class = http://terminology.hl7.org/CodeSystem/v3-ActCode#SS "short stay"
* serviceType = http://snomed.info/sct#310160007 "Ophthalmology service"
* subject = Reference(Patient/patient-nhi)
* period.start = "2026-08-11T07:30:00+12:00"
* period.end = "2026-08-11T13:00:00+12:00"

Instance: procedure-cataract-surgery
InstanceOf: Procedure
Description: "Cataract surgery performed during encounter-cataract-surgery"
Usage: #example

* status = #completed
* code = http://snomed.info/sct#110473004 "Cataract surgery"
* subject = Reference(Patient/patient-nhi)
* encounter = Reference(Encounter/encounter-cataract-surgery)
* performedDateTime = "2026-08-11T10:00:00+12:00"


//=== Flu vaccination at pharmacy ===
Instance: organization-community-pharmacy
InstanceOf: NzOrganization
Description: "Example community pharmacy"
Usage: #example

* name = "Example Community Pharmacy"

Instance: encounter-pharmacy-flu-vaccination
InstanceOf: NzEncounter
Description: "Flu vaccination at pharmacy: class AMB | serviceType Immunisation service | no type, with the vaccination represented as an Immunization and the pharmacy as the service provider"
Usage: #example

* status = #finished
* class = http://terminology.hl7.org/CodeSystem/v3-ActCode#AMB "ambulatory"
* serviceType = http://snomed.info/sct#171791000210102 "Immunisation service"
* subject = Reference(Patient/patient-nhi)
* serviceProvider = Reference(Organization/organization-community-pharmacy)
* period.start = "2026-04-20T14:00:00+12:00"
* period.end = "2026-04-20T14:20:00+12:00"

Instance: immunization-pharmacy-flu-vaccination
InstanceOf: Immunization
Description: "Influenza vaccination given during encounter-pharmacy-flu-vaccination"
Usage: #example

* status = #completed
* vaccineCode = http://snomed.info/sct#1181000221105 "Influenza virus antigen only vaccine product"
* patient = Reference(Patient/patient-nhi)
* encounter = Reference(Encounter/encounter-pharmacy-flu-vaccination)
* occurrenceDateTime = "2026-04-20T14:10:00+12:00"
* performer.actor = Reference(Organization/organization-community-pharmacy)


//=== NES qualified encounter (minimal) ===
// Only status, class and period - adding anything else (subject, type, serviceType, ...) breaks NesEncounter conformance
Instance: encounter-nes-qualified-minimal
InstanceOf: NzEncounter
Title: "Minimal encounter compatible with NES"
Description: "A finished primary care encounter carrying only the elements permitted by the NES qualified-encounter profile (status, class, period). Conforms to both NzEncounter and NesEncounter."
Usage: #example

* status = #finished
* class = http://terminology.hl7.org/CodeSystem/v3-ActCode#AMB "ambulatory"
* period.start = "2026-06-15T09:30:00+12:00"
* period.end = "2026-06-15T09:45:00+12:00"


//=== NMDS: one admission reported as two events ===
// NMDS code table values are carried as text - the NMDS code tables have no FHIR code system URLs yet
Instance: encounter-nmds-admission
InstanceOf: NzEncounter
Title: "Hospital admission (encompassing NMDS events)"
Description: "An acute inpatient admission that is reported to NMDS as two events. Each event is a separate Encounter that references this one through partOf."
Usage: #example

* status = #finished
* class = http://terminology.hl7.org/CodeSystem/v3-ActCode#IMP "inpatient encounter"
* priority = http://terminology.hl7.org/CodeSystem/v3-ActPriority#EM "emergency"
* priority.text = "NMDS admission type AC - Acute"
* subject = Reference(Patient/patient-nhi)
* period.start = "2026-11-02T14:20:00+13:00"
* period.end = "2026-11-12T11:00:00+13:00"
* hospitalization.admitSource.text = "NMDS admission source R - Routine admission"
* hospitalization.dischargeDisposition.text = "NMDS event end type DR - Ended routinely"
* serviceProvider.display = "Example Hospital"

Instance: encounter-nmds-event-medicine
InstanceOf: NzEncounter
Title: "NMDS event: general medicine (statistical discharge)"
Description: "The first NMDS event of the admission: general medicine, ending with event end type DW (discharge to another service within the same facility)."
Usage: #example

* identifier.type.text = "NMDS PMS unique identifier"
* identifier.value = "PMS0012345678"
* status = #finished
* class = http://terminology.hl7.org/CodeSystem/v3-ActCode#IMP "inpatient encounter"
* type.text = "NMDS event type IP - Non-psychiatric inpatient event"
* serviceType = http://snomed.info/sct#700232004 "General medicine service"
* serviceType.text = "General medicine"
* priority = http://terminology.hl7.org/CodeSystem/v3-ActPriority#EM "emergency"
* priority.text = "NMDS admission type AC - Acute"
* subject = Reference(Patient/patient-nhi)
* period.start = "2026-11-02T14:20:00+13:00"
* period.end = "2026-11-06T10:00:00+13:00"
* hospitalization.admitSource.text = "NMDS admission source R - Routine admission"
* hospitalization.dischargeDisposition.text = "NMDS event end type DW - Discharge to other service within same facility"
* partOf = Reference(Encounter/encounter-nmds-admission)

// No priority or admitSource - not illustrated for an internal statistical transfer
Instance: encounter-nmds-event-rehabilitation
InstanceOf: NzEncounter
Title: "NMDS event: rehabilitation"
Description: "The second NMDS event of the admission: rehabilitation in the same facility, ending routinely (DR)."
Usage: #example

* identifier.type.text = "NMDS PMS unique identifier"
* identifier.value = "PMS0012345679"
* status = #finished
* class = http://terminology.hl7.org/CodeSystem/v3-ActCode#IMP "inpatient encounter"
* type.text = "NMDS event type IP - Non-psychiatric inpatient event"
* serviceType = http://snomed.info/sct#310129007 "Rehabilitation service"
* serviceType.text = "Assessment, treatment and rehabilitation"
* subject = Reference(Patient/patient-nhi)
* period.start = "2026-11-06T10:00:00+13:00"
* period.end = "2026-11-12T11:00:00+13:00"
* hospitalization.dischargeDisposition.text = "NMDS event end type DR - Ended routinely"
* partOf = Reference(Encounter/encounter-nmds-admission)
