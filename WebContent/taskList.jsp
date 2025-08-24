<!-- Replace the form in the modal with this simpler version -->
<form id="updateTaskForm" action="updateTask.jsp" method="post">
    <input type="hidden" id="taskId" name="taskId">
    
    <div class="form-group">
        <label class="form-label" for="status">Status</label>
        <select id="status" name="status" class="form-control">
            <option value="New">New</option>
            <option value="In Progress">In Progress</option>
            <option value="Completed">Completed</option>
            <option value="Pending">Pending</option>
        </select>
    </div>
    
    <div class="form-group">
        <label class="form-label" for="comment">Comment</label>
        <textarea id="comment" name="comment" class="form-control" rows="3"></textarea>
    </div>
    
    <div class="form-group">
        <button type="submit" class="btn btn-success">Update Task</button>
        <button type="button" class="btn btn-danger" onclick="closeUpdateModal()">Cancel</button>
    </div>
</form>