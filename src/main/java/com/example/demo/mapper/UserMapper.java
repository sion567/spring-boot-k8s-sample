package com.example.demo.mapper;

import com.example.demo.dto.UserResponseDTO;
import com.example.demo.entity.User;
import org.mapstruct.Mapper;

import java.util.List;

@Mapper(componentModel = "spring")
public interface UserMapper {
    UserResponseDTO toDTO(User obj);

    List<UserResponseDTO> toDTOList(List<User> users);
}