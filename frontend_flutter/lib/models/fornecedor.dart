class FornecedorModel {
  final int id;
  final String cnpj;
  final String razaoSocial;
  final String? telefone;
  final String? email;

  const FornecedorModel({
    required this.id,
    required this.cnpj,
    required this.razaoSocial,
    this.telefone,
    this.email,
  });

  factory FornecedorModel.fromJson(Map<String, dynamic> json) => FornecedorModel(
        id: json['id'] as int,
        cnpj: json['cnpj'] as String,
        razaoSocial: json['razao_social'] as String,
        telefone: json['telefone'] as String?,
        email: json['email'] as String?,
      );
}
