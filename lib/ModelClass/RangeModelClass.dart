class RangeModelClass {
  String? val;
  String? keyword;

  RangeModelClass({this.val, this.keyword});

  RangeModelClass.fromJson(Map<String, dynamic> json) {
    val = json['val'];
    keyword = json['keyword'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['val'] = val;
    data['keyword'] = keyword;
    return data;
  }
}
