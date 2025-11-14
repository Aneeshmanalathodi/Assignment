class AssignmentRequest {
  final String employeeName;
  final String destinationCountry;
  final DateTime startDate;
  final String ? visaType;

  AssignmentRequest({
required this.employeeName,
required this.destinationCountry,
required this.startDate,
this.visaType
  });

  Map<String,dynamic>toJson(){
    return{
      'employeeName':employeeName,
      'destinationCountry': destinationCountry,
      'startDate':startDate,
      'visaType': visaType,
    };
  }
  AssignmentRequest copyWith({
    String? employeeName,
    String? destinationCountry,
    DateTime? startDate,
    String? visaType

  })
  {
    return AssignmentRequest(
      employeeName: employeeName??this.employeeName, 
      destinationCountry: employeeName??this.destinationCountry,
       startDate: startDate?? this.startDate,
       visaType: visaType??this.visaType
       );
  }
}