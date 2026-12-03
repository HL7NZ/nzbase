### Categorising encounters

FHIR categorises an encounter using the three elements in R4. Ideally, each would answer a different question about the encounter. The terminologies bound to these elements, however, do not always keep those questions entirely separate. NZ Base should attempt to keep the three elements as orthogonal as the current model allows, even if some overlap is unavoidable. The three elements are:

| Element | Question it answers | Examples |
|---|---|---|
| `class` | In what care setting does the encounter occur? | ambulatory, emergency, inpatient, home, virtual |
| `serviceType` | What health service is being provided? | general practice, endoscopy, immunisation |
| `type` | What kind of encounter is it? | initial consultation, follow-up, annual review, assessment |

The reason for the encounter, and any procedures, immunisations or other interventions, are not part of this categorisation. Record them in `reasonCode` or `reasonReference`, or in resources such as `Condition`, `Procedure` or `Immunization` that reference the encounter. The `type` element is the broadest of these three, with significant scope for covering more than one dimension if not carefully constrained. Typically, in FHIR, it is used where `class` and `serviceType` do not already convey enough information about the kind of encounter. For example, a general practice encounter may be described with a `class` of `AMB` and a `serviceType` of *General practice service*, but the `type` may distinguish whether it is an initial consultation, a follow-up or an annual review - or if such distinctions are not relevant, `type` may be omitted.

#### `class`

`class` is required (1..1 in R4) and uses the base FHIR binding to v3 ActEncounterCode. It describes the patient's relationship to the care setting. `class` records the care setting, not urgency.

| Code | Display | Use for |
|---|---|---|
| `AMB` | ambulatory | Patient not admitted, e.g. general practice, outpatient clinic, community pharmacy |
| `EMER` | emergency | Emergency department |
| `FLD` | field | Outside both a healthcare facility and the patient's home, e.g. ambulance attendance at the scene |
| `HH` | home health | In the patient's home, e.g. district nursing |
| `VR` | virtual | Patient and clinician not in the same place, e.g. video or phone |
| `SS` | short stay | Day-case admission, e.g. day surgery |
| `ACUTE` | inpatient acute | Admission for acute care |
| `NONAC` | inpatient non-acute | Admission for non-acute care, e.g. rehabilitation |
| `IMP` | inpatient encounter | Admission where `ACUTE` or `NONAC` is not known |
| `OBSENC` | observation encounter | Observation without inpatient admission |
| `PRENC` | pre-admission | Pre-admission assessment |

In NZ, "acute" often means an unplanned admission, as opposed to an elective one. In FHIR, `ACUTE` means acute-care inpatient treatment, as opposed to non-acute care such as rehabilitation (`NONAC`). It describes the kind of care, not whether the admission was planned, so an elective surgical admission is `ACUTE`. Record planned or unplanned using `priority`. NZ Base could just use IMP or it could decide to just use ACUTE and NONAC, to reduce confusion. Or all three could be used, with IMP for when the care type is unknown. This should be based on requiements. 

#### `serviceType`

`serviceType` records the health service being provided. The suggested extensible binding is to the NZ Health Service Type SNOMED CT reference set (`461000210102`), for example:

* `788007007` General practice service
* `659831000210108` Hospital-based orthopaedic outpatient service
* `171791000210102` Immunisation service
* `537311000210105` Maternal mental health service

The organisation providing the service, such as a pharmacy, is recorded in `serviceProvider`, not `serviceType`.

`serviceType` may overlap with linked resources. For example, an encounter with `serviceType` *Immunisation service* will usually have a linked `Immunization`. This is expected: it lets the encounter be understood without resolving what it links to.

#### `type`

`type` records the kind of encounter where `class` and `serviceType` do not already convey it. For example, it distinguishes whether a general practice encounter is an initial consultation, a follow-up or an annual review.

`type` is optional. It should be ommitted where it would only restate information already present in `class` or `serviceType`. So, for example Encounters for a single procedure or immunisation usually have no `type`.

`type` has an suggested binding to descendants of SNOMED CT `308335008 |Patient encounter procedure|`. Many concepts in this hierarchy also imply a setting, service or clinical problem. Prefer concepts that describe only the kind of encounter. Constraining the concepts allowed for `type` is recommended to ensure consistency.

### Examples

| Scenario | `class` | `type` | `serviceType` | Recorded elsewhere |
|---|---|---|---|---|
| [GP consultation for respiratory illness](Encounter-encounter-gp-consultation.html) | AMB | Consultation | General practice service | Symptoms or diagnosis in `reasonCode` or `Condition` |
| [Orthopaedic outpatient follow-up](Encounter-encounter-orthopaedic-follow-up.html) | AMB | Follow-up encounter | Hospital-based orthopaedic outpatient service | |
| [Flu vaccination at a community pharmacy](Encounter-encounter-pharmacy-flu-vaccination.html) | AMB | *(none)* | Immunisation service | Vaccination in `Immunization`; pharmacy in `serviceProvider` |
| [Outpatient colonoscopy](Encounter-encounter-colonoscopy.html) | AMB | *(none)* | Endoscopy service | Colonoscopy in `Procedure` |
| [Day-case cataract surgery](Encounter-encounter-cataract-surgery.html) | SS | *(none)* | Ophthalmology service | Cataract extraction in `Procedure` |

### Relationship to other New Zealand specifications

NzEncounter is the base Encounter profile for New Zealand. Several national specifications use Encounter for narrower purposes. This section records how they align with NzEncounter, so that an Encounter recorded for one purpose can be reused for another without transformation.

**Principle: keep NzEncounter's mandatory elements minimal.** NzEncounter requires only `status` and `class`. Specifications built on NZ Base may make elements mandatory, prohibit elements or add extensions. NZ Base itself avoids making further elements mandatory, because that would break specifications that deliberately carry a minimal Encounter (see NES below). Requirements such as a mandatory `subject` or `serviceType` belong in profiles derived from NzEncounter.

#### National Enrolment Service (NES)

The [NES FHIR IG](https://nes-ig.hip.digital.health.nz/) (version 1.4.10) represents a patient's enrolment with a primary care provider as an EpisodeOfCare (the NES Enrolment profile). Encounter appears in one place: the *qualified encounter* for an enrolment.

**How NES uses Encounter**

* The `enrolment-encounter` extension (`http://hl7.org.nz/fhir/StructureDefinition/enrolment-encounter`) on EpisodeOfCare references the last qualified Encounter for the enrolment. The NES Enrolment profile also allows that Encounter to be contained in the EpisodeOfCare.
* The NesEncounter profile (`http://hl7.org.nz/fhir/StructureDefinition/NesEncounter`) restricts Encounter to `identifier`, `status`, `class` and `period`. It prohibits all other elements, including `subject`, `type`, `serviceType`, `participant` and `episodeOfCare`.
* NesEncounter is currently derived from the core R4 Encounter, not from NzEncounter.

**Alignment**

| Element | NzEncounter | NesEncounter | Alignment |
|---|---|---|---|
| `status` | 1..1, EncounterStatus (required) | 1..1, EncounterStatus (required) | Aligned |
| `class` | 1..1, ActEncounterCode (extensible) | 1..1, ActEncounterCode (extensible) | Aligned. `class.system` must be populated |
| `period` | 0..1 | 0..1 | Aligned |
| `identifier` | 0..* | 0..* | Aligned |
| All other elements | Optional | Prohibited (0..0) | NesEncounter is a strict subset |

An Encounter that conforms to NesEncounter also conforms to NzEncounter, as long as `class` includes its code system. The reverse does not hold, by design: NES carries only what is needed to record the qualifying event, and the patient is identified by the EpisodeOfCare that holds it.

**Guidance**

* `Encounter.episodeOfCare` is the general way to link an Encounter to an episode of care such as an enrolment. Where a specification instead holds a pointer from the episode to one particular encounter, as NES does with `enrolment-encounter`, that pointer is a derived value (for example "the latest qualifying encounter"). It should agree with the encounters recorded against the episode.
* What makes an encounter *qualified* for enrolment purposes is an NES business rule and is not modelled in NZ Base. A primary care consultation recorded as a full NzEncounter (for example, the [GP consultation example](Encounter-encounter-gp-consultation.html)) carries everything needed to make that decision. NES uses only a subset of it.
* Populate `period.end` when `status` is `finished`.

**Example**

[Minimal NES-compatible encounter](Encounter-encounter-nes-qualified-minimal.html) contains only `status`, `class` (with its system) and `period`, so it conforms to both NzEncounter and NesEncounter.

For illustration only, this fragment (not validated by this IG) shows how NES carries such an Encounter inside an enrolment. A reference to a contained resource uses the `#` prefix:

```json
{
  "resourceType": "EpisodeOfCare",
  "contained": [
    {
      "resourceType": "Encounter",
      "id": "qualified-encounter",
      "status": "finished",
      "class": { "system": "http://terminology.hl7.org/CodeSystem/v3-ActCode", "code": "AMB" },
      "period": { "start": "2026-06-15T09:30:00+12:00", "end": "2026-06-15T09:45:00+12:00" }
    }
  ],
  "extension": [
    {
      "url": "http://hl7.org.nz/fhir/StructureDefinition/enrolment-encounter",
      "valueReference": { "reference": "#qualified-encounter" }
    }
  ]
}
```

#### National Minimum Dataset (Hospital Events) (NMDS)

The [NMDS](https://www.tewhatuora.govt.nz/our-health-system/data-and-statistics/nz-health-statistics/data-references/file-specifications/) is Health NZ's national collection of public and private hospital discharge information for same-day and multi-day inpatients, including psychiatric inpatients. It is reported in a file format (NMDS File Specification, file version 015.0), not in FHIR. This section describes how an NMDS event is represented with NzEncounter, so that FHIR-based hospital systems can derive NMDS reporting from their Encounter data.

**One NMDS event = one Encounter**

An NMDS event is not always a whole hospital stay. Some event end types are statistical discharges: DW (discharge to another service within the same facility) and DF (change of funder). One admission can therefore produce several NMDS events. Represent:

* the whole admission as one Encounter (class `IMP`), and
* each NMDS event as its own Encounter, with `partOf` referencing the admission Encounter.

Use `classHistory` only for changes of care setting within a single event. Because NMDS starts a new event when the health specialty changes, each event Encounter has a single `serviceType`.

**`class` and urgency**

* All NMDS events (event types IP, IM and BT) are admitted patient care: use class `IMP`, including for same-day admissions, which NMDS reports as inpatient events.
* The NMDS event type is not an encounter class. A psychiatric inpatient event (IM) is `IMP` with a mental health `serviceType`.
* NMDS admission type AC ("Acute") means an unplanned admission, which is about urgency. Record it in `priority`. It is **not** the ActCode `ACUTE` class, which describes an acute level of inpatient care.

**Mapping**

| NMDS field | NzEncounter element | Notes |
|---|---|---|
| NHI number | `subject` | NMDS requires it; an NMDS profile would make `subject` 1..1 |
| PMS unique identifier, event local identifier | `identifier` | No NZ naming systems yet (see open issues) |
| Event start / end datetime | `period` | Psychiatric inpatient (IM) events may have no end datetime; use `status` = `in-progress` |
| Event type (IP, IM, BT) | `type` (as an additional coding) | Not `class` (see above) |
| Health specialty code | `serviceType` | SNOMED CT concept from the NZ service type refset, plus the NMDS health specialty code once a code system exists |
| Admission type (AA, AC, WN, AP, RL) | `priority` | Example binding; ActPriority can be used alongside the NMDS value |
| Admission source (R, T); facility transfer from | `hospitalization.admitSource`; `hospitalization.origin` | |
| Event end type; facility transfer to | `hospitalization.dischargeDisposition`; `hospitalization.destination` | DW and DF are statistical discharges (see above) |
| Facility code | `location.location` | Legacy facility code; mapping to HPI Facility ID needed |
| Agency code | `serviceProvider` | Legacy agency code; mapping to HPI Organisation ID needed |
| Diagnoses (HD records, diagnosis types A, B, E, M, V) | `diagnosis.condition` → Condition | Diagnosis type → `diagnosis.use`; diagnosis number → `diagnosis.rank`; free-text description → `CodeableConcept.text` |
| Procedures (HD records, diagnosis type O) | Procedure resources with `Procedure.encounter` | Procedures are recorded separately, not in Encounter |
| Leave days; psychiatric leave (end type DL) | `statusHistory` with status `onleave` | FHIR R6 moves status and class history into a separate EncounterHistory resource |
| Purchaser, funding agency, accident flag, ACC claim number | — | No NZ Base element yet (see open issues) |
| Ventilation, NIV and ICU hours; weight on admission; birth event fields; legal status | — | For an NMDS-specific profile (Observations or extensions) |
| Domicile, ethnicity, sex, NZ residency | Patient | NMDS reports these as at the event; see open issues |

**Examples**

These examples show one acute admission that produced two NMDS events: general medicine, then a statistical discharge (DW) to rehabilitation in the same facility.

* [Admission](Encounter-encounter-nmds-admission.html): the encompassing hospital stay.
* [NMDS event 1: general medicine](Encounter-encounter-nmds-event-medicine.html): ends with event end type DW.
* [NMDS event 2: rehabilitation](Encounter-encounter-nmds-event-rehabilitation.html): ends routinely (DR).

NMDS code table values are carried as `text` in these examples because the NMDS code tables do not yet have FHIR code system URLs.

**Open issues**

* FHIR CodeSystems for the NMDS code tables (event type, admission source, admission type, event end type, health specialty, diagnosis type) would need publishing.
* A ConceptMap from NMDS health specialty codes to the NZ service type refset, also usable for NNPAC.
* Naming systems for ICD-10-AM and ACHI (with the edition in `Coding.version`), for NMDS identifiers, and for legacy facility and agency codes or their mapping to HPI.
* How to represent funding (principal purchaser, funding agency, ACC claim number). NNPAC needs this too, so it may belong in NZ Base.
* Where to record the condition onset flag (present on admission or arising during the episode). R4 Encounter.diagnosis has no element for it.
* How to record demographics as at the event (versioned `subject` reference or contained snapshot).
