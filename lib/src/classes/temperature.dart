class Temperature{

  double celsius;
  late double fahrenheit;

  Temperature({
    required this.celsius
  }){
    fahrenheit = (celsius * (9/5)) + 32;
  }

}