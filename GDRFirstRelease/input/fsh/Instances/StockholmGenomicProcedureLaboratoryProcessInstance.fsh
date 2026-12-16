Instance: StockholmGenomicProcedureLaboratoryProcessExample
InstanceOf: StockholmGenomicProcedureLaboratoryProcess
Usage: #example
Title: "Stockholm Genomic Laboratory Process example"
Description: "Example laboratory process procedure."

* status = #completed
* code.coding[0].system = "http://snomed.info/sct"
* code.coding[0].code = #108252007
* code.coding[0].display = "Laboratory procedure (procedure)"
* subject = Reference(StockholmGenomicPatientExample)
* performer.actor.type = "Organization"
* performer.actor.identifier.system = "https://example.org/fhir/NamingSystem/organization"
* performer.actor.identifier.value = "example-laboratory"
* performer.onBehalfOf.type = "Organization"
* performer.onBehalfOf.identifier.system = "https://example.org/fhir/NamingSystem/organization"
* performer.onBehalfOf.identifier.value = "example-requester"
* extension[genomic-library-preparation].valueReference = Reference(StockholmGenomicProcedureLibraryPreparationExample)
* extension[nucleic-acid-sequencing].valueReference = Reference(StockholmGenomicProcedureNucleicAcidSequencingExample)
* extension[focus].valueReference = Reference(StockholmGenomicSpecimenExample)
