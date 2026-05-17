using ApiLab6.Models;
using Microsoft.AspNetCore.Mvc;

namespace ApiLab6.Controllers;

[ApiController]
[Route("api/[controller]")]
public class UsersController : ControllerBase
{
    private static readonly List<User> Users =
    [
        new User
        {
            Id = 1,
            Name = "Nguyen Van An",
            Email = "an@example.com",
            Password = "123456",
            Role = "Admin"
        },
        new User
        {
            Id = 2,
            Name = "Tran Thi Binh",
            Email = "binh@example.com",
            Password = "123456",
            Role = "User"
        }
    ];

    private static int _nextId = 3;

    [HttpGet]
    public ActionResult<IEnumerable<User>> GetUsers()
    {
        return Ok(Users);
    }

    [HttpGet("{id:int}")]
    public ActionResult<User> GetUser(int id)
    {
        var user = Users.FirstOrDefault(item => item.Id == id);
        return user is null ? NotFound() : Ok(user);
    }

    [HttpPost]
    public ActionResult<User> CreateUser(User user)
    {
        user.Id = _nextId++;
        Users.Add(user);
        return CreatedAtAction(nameof(GetUser), new { id = user.Id }, user);
    }

    [HttpPut("{id:int}")]
    public IActionResult UpdateUser(int id, User user)
    {
        var existingUser = Users.FirstOrDefault(item => item.Id == id);
        if (existingUser is null)
        {
            return NotFound();
        }

        existingUser.Name = user.Name;
        existingUser.Email = user.Email;
        existingUser.Password = user.Password;
        existingUser.Role = user.Role;

        return NoContent();
    }

    [HttpDelete("{id:int}")]
    public IActionResult DeleteUser(int id)
    {
        var user = Users.FirstOrDefault(item => item.Id == id);
        if (user is null)
        {
            return NotFound();
        }

        Users.Remove(user);
        return NoContent();
    }
}
