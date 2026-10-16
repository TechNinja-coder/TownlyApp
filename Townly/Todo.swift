//
//  Todo.swift
//  MyApp
//
//  Created by Sanjith Sridharan on 10/2/26.
//


import Foundation

struct Todo: Identifiable, Decodable {
  var id: Int
  var name: String
}