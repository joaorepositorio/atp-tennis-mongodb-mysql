db = db.getSiblingDB("atp");

db.atpplayers.aggregate([
  // Converte cada documento num array, o que torna os nomes dos
  // campos acessíveis como dados
  { $project: { campos: { $objectToArray: "$$ROOT" } } },
  // Cada campo torna-se num documento separado
  { $unwind: "$campos" },
  // Agrupa o nome do campo e os respetivos tipos distintos
  // encontrados
  {
    $group: {
      _id: "$campos.k",
      tipos: { $addToSet: { $type: "$campos.v" } }
    }
  },
  // Ordena alfabeticamente pelo nome do campo
  { $sort: { _id: 1 } }
])

db.atpplayers.aggregate([
  { $project: { campos: { $objectToArray: "$$ROOT" } } },
  { $unwind: "$campos" },
  // Mantém apenas os pares com "null"
  { $match: { "campos.v": "null" } },
  // Agrupa pelo nome do campo e conta as ocorrências de "null"
  { $group: { _id: "$campos.k", quantidade: { $sum: 1 } } },
  // Ordena pela quantidade de ocorrências "null"
  { $sort: { quantidade: -1 } }
])

db.atpplayers.aggregate([
  { $project: { campos: { $objectToArray: "$$ROOT" } } },
  { $unwind: "$campos" },
  // Mantém apenas os pares com uma string vazia
  {
    $match: {
      $expr: {
        $and: [
          // O campo tem que ser vazio
          { $eq: ["$campos.v", ""] }
        ]
      }
    }
  },
  // Agrupa pelo nome do campo e conta as ocorrências de "" 
  { $group: { _id: "$campos.k", quantidade: { $sum: 1 } } },
  // Ordena pela quantidade de ocorrências ""
  { $sort: { quantidade: -1 } }
])

db.atpplayers.updateMany(
  { "Hand": { $in: ["null"] } },
  { $set: { "Hand": null } }
)

db.atpplayers.updateMany(
  { "Score": { $in: ["null"] } },
  { $set: { "Score": null } }
)

db.atpplayers.updateMany(
  { "Height": { $in: ["NA"] } },
  { $set: { "Height": null } }
)

db.atpplayers.updateMany(
  { "GameRank": { $in: ["", "-"] } },
  { $set: { "GameRank": null } }
)

db.atpplayers.updateMany(
  { Score: { $type: "int" } },
  [ { $set: { Score: {
      $convert: { input: "$Score", to: "string", onError: null, onNull: null }
  } } } ]
)
