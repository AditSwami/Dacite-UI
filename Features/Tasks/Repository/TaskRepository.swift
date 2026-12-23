//
//  TaskRepository.swift
//  Dacite-UI
//
//  Created by Adit Swami on 12/23/26.
//

struct TaskRepository {
    let client: APIClient
    
    func getTodaysTasks() async throws -> [GoalTask] {
        try await client.send("/tasks/get/todays")
    }
}
