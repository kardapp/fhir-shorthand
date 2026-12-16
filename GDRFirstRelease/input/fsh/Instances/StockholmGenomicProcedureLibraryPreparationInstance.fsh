Instance: StockholmGenomicProcedureLibraryPreparationExample
InstanceOf: StockholmGenomicProcedureLibraryPreparation
Usage: #example
Title: "Stockholm Genomic Library Preparation example"
Description: "Example library preparation procedure."

* status = #completed
* code.coding[0].system = "http://snomed.info/sct"
* code.coding[0].code = #56245008
* code.coding[0].display = "Specimen preparation (procedure)"
* subject = Reference(StockholmGenomicPatientExample)
* performer.actor.type = "Organization"
* performer.actor.identifier.system = "https://example.org/fhir/NamingSystem/organization"
* performer.actor.identifier.value = "example-laboratory"
* performer.onBehalfOf.type = "Organization"
* performer.onBehalfOf.identifier.system = "https://example.org/fhir/NamingSystem/organization"
* performer.onBehalfOf.identifier.value = "example-requester"
* usedReference = Reference(BioinformaticsPipelineDevice-Example)
* partOf = Reference(StockholmGenomicProcedureLaboratoryProcessExample)
* extension[panel-name].valueString = "Test panel"
* extension[focus].valueReference = Reference(StockholmGenomicSpecimenExample)
